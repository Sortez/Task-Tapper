#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::net::{SocketAddr, UdpSocket};
use std::sync::OnceLock;
use std::thread;
use std::time::Duration;

use windows::Win32::Foundation::{CloseHandle, HWND, LPARAM, LRESULT, RECT, WPARAM};
use windows::Win32::Graphics::Gdi::{
    GetMonitorInfoW, MonitorFromWindow, MONITORINFO, MONITOR_DEFAULTTONEAREST,
};
use windows::Win32::System::Threading::{
    GetCurrentThreadId, OpenProcess, WaitForSingleObject, INFINITE, PROCESS_SYNCHRONIZE,
};
use windows::Win32::UI::WindowsAndMessaging::{
    CallNextHookEx, DispatchMessageW, GetClassNameW, GetDesktopWindow, GetForegroundWindow,
    GetMessageW, GetShellWindow, GetWindowRect, GetWindowThreadProcessId, IsIconic,
    IsWindowVisible, PostThreadMessageW, SetWindowsHookExW, TranslateMessage, UnhookWindowsHookEx,
    KBDLLHOOKSTRUCT, LLKHF_UP, MSG, WH_KEYBOARD_LL, WH_MOUSE_LL, WM_KEYDOWN, WM_KEYUP,
    WM_LBUTTONDOWN, WM_LBUTTONUP, WM_MBUTTONDOWN, WM_MBUTTONUP, WM_QUIT, WM_RBUTTONDOWN,
    WM_RBUTTONUP, WM_SYSKEYDOWN, WM_SYSKEYUP, WM_XBUTTONDOWN, WM_XBUTTONUP,
};

const KIND_KEYBOARD: u8 = 1;
const KIND_MOUSE: u8 = 2;
const KIND_FULLSCREEN: u8 = 3;

const MOUSE_LEFT: u32 = 1;
const MOUSE_RIGHT: u32 = 2;
const MOUSE_MIDDLE: u32 = 3;
const MOUSE_X: u32 = 4;

struct HookSender {
    socket: UdpSocket,
    target: SocketAddr,
}

static SENDER: OnceLock<HookSender> = OnceLock::new();

#[inline]
fn encode_packet(kind: u8, is_down: bool, code: u32) -> [u8; 6] {
    let mut buf = [0u8; 6];
    buf[0] = kind;
    buf[1] = if is_down { 1 } else { 0 };
    buf[2..6].copy_from_slice(&code.to_le_bytes());
    buf
}

#[inline]
fn send_event(kind: u8, is_down: bool, code: u32) {
    if let Some(sender) = SENDER.get() {
        let pkt = encode_packet(kind, is_down, code);
        let _ = sender.socket.send_to(&pkt, sender.target);
    }
}

unsafe extern "system" fn ll_keyboard_proc(code: i32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    if code >= 0 {
        let kb = &*(lparam.0 as *const KBDLLHOOKSTRUCT);
        let msg = wparam.0 as u32;
        let is_up = msg == WM_KEYUP || msg == WM_SYSKEYUP || (kb.flags.0 & LLKHF_UP.0) != 0;
        let is_down = msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN;
        if is_up {
            send_event(KIND_KEYBOARD, false, kb.vkCode);
        } else if is_down {
            send_event(KIND_KEYBOARD, true, kb.vkCode);
        }
    }
    CallNextHookEx(None, code, wparam, lparam)
}

unsafe extern "system" fn ll_mouse_proc(code: i32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    if code >= 0 {
        let msg = wparam.0 as u32;
        let mapped = match msg {
            WM_LBUTTONDOWN => Some((true, MOUSE_LEFT)),
            WM_LBUTTONUP => Some((false, MOUSE_LEFT)),
            WM_RBUTTONDOWN => Some((true, MOUSE_RIGHT)),
            WM_RBUTTONUP => Some((false, MOUSE_RIGHT)),
            WM_MBUTTONDOWN => Some((true, MOUSE_MIDDLE)),
            WM_MBUTTONUP => Some((false, MOUSE_MIDDLE)),
            WM_XBUTTONDOWN => Some((true, MOUSE_X)),
            WM_XBUTTONUP => Some((false, MOUSE_X)),
            _ => None,
        };
        if let Some((is_down, btn)) = mapped {
            send_event(KIND_MOUSE, is_down, btn);
        }
    }
    CallNextHookEx(None, code, wparam, lparam)
}

fn spawn_parent_watcher(parent_pid: u32, main_thread_id: u32) {
    thread::spawn(move || unsafe {
        if let Ok(handle) = OpenProcess(PROCESS_SYNCHRONIZE, false, parent_pid) {
            let _ = WaitForSingleObject(handle, INFINITE);
            let _ = CloseHandle(handle);
            let _ = PostThreadMessageW(main_thread_id, WM_QUIT, WPARAM(0), LPARAM(0));
        }
    });
}

unsafe fn is_foreground_fullscreen(parent_pid: Option<u32>) -> bool {
    let hwnd: HWND = GetForegroundWindow();
    if hwnd.0.is_null() {
        return false;
    }
    if hwnd == GetDesktopWindow() || hwnd == GetShellWindow() {
        return false;
    }
    if !IsWindowVisible(hwnd).as_bool() || IsIconic(hwnd).as_bool() {
        return false;
    }

    // Ignore our own Task-Tapper windows (overlay, studio hub, reminder popup)
    if let Some(ppid) = parent_pid {
        let mut fg_pid: u32 = 0;
        GetWindowThreadProcessId(hwnd, Some(&mut fg_pid));
        if fg_pid == ppid {
            return false;
        }
    }

    // Ignore Windows Desktop / Explorer shell hosts
    let mut class_buf = [0u16; 64];
    let len = GetClassNameW(hwnd, &mut class_buf);
    if len > 0 {
        let cls = String::from_utf16_lossy(&class_buf[..len as usize]);
        if cls == "Progman" || cls == "WorkerW" || cls == "Shell_TrayWnd" {
            return false;
        }
    }

    let mut win_rect = RECT::default();
    if GetWindowRect(hwnd, &mut win_rect).is_err() {
        return false;
    }

    let mon = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
    if mon.0.is_null() {
        return false;
    }
    let mut mon_info = MONITORINFO {
        cbSize: std::mem::size_of::<MONITORINFO>() as u32,
        ..Default::default()
    };
    if !GetMonitorInfoW(mon, &mut mon_info).as_bool() {
        return false;
    }

    let mr = mon_info.rcMonitor;
    win_rect.left <= mr.left
        && win_rect.top <= mr.top
        && win_rect.right >= mr.right
        && win_rect.bottom >= mr.bottom
}

fn spawn_fullscreen_watcher(parent_pid: Option<u32>) {
    thread::spawn(move || {
        let mut last_state: Option<bool> = None;
        loop {
            let is_fs = unsafe { is_foreground_fullscreen(parent_pid) };
            if last_state != Some(is_fs) {
                last_state = Some(is_fs);
                send_event(KIND_FULLSCREEN, is_fs, 0);
            }
            thread::sleep(Duration::from_millis(300));
        }
    });
}

fn main() -> windows::core::Result<()> {
    let mut args = std::env::args().skip(1);
    let port: u16 = args
        .next()
        .and_then(|s| s.parse().ok())
        .unwrap_or(45678);
    let parent_pid: Option<u32> = args.next().and_then(|s| s.parse().ok());

    let socket = UdpSocket::bind("127.0.0.1:0").expect("Failed to bind UDP socket");
    let _ = socket.set_nonblocking(true);
    let target: SocketAddr = format!("127.0.0.1:{port}").parse().unwrap();
    let _ = SENDER.set(HookSender { socket, target });

    unsafe {
        if let Some(pid) = parent_pid {
            let main_tid = GetCurrentThreadId();
            spawn_parent_watcher(pid, main_tid);
        }
        spawn_fullscreen_watcher(parent_pid);

        let kb_hook = SetWindowsHookExW(WH_KEYBOARD_LL, Some(ll_keyboard_proc), None, 0)?;
        let ms_hook = SetWindowsHookExW(WH_MOUSE_LL, Some(ll_mouse_proc), None, 0)?;

        let mut msg = MSG::default();
        while GetMessageW(&mut msg, None, 0, 0).as_bool() {
            let _ = TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }

        let _ = UnhookWindowsHookEx(kb_hook);
        let _ = UnhookWindowsHookEx(ms_hook);
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn packet_encodes_kind_state_and_little_endian_code() {
        let pkt_down = encode_packet(KIND_KEYBOARD, true, 0x41);
        assert_eq!(pkt_down, [1, 1, 0x41, 0, 0, 0]);

        let pkt_up = encode_packet(KIND_MOUSE, false, MOUSE_RIGHT);
        assert_eq!(pkt_up, [2, 0, 2, 0, 0, 0]);

        let pkt_fs = encode_packet(KIND_FULLSCREEN, true, 0);
        assert_eq!(pkt_fs, [3, 1, 0, 0, 0, 0]);
    }
}
