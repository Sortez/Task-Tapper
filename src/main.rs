#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::cell::RefCell;
use std::collections::HashSet;
use std::ptr::copy_nonoverlapping;
use std::sync::atomic::{AtomicIsize, Ordering};

use image::imageops::FilterType;
use image::{DynamicImage, ImageFormat, RgbaImage};
use windows::core::{w, PCWSTR};
use windows::Win32::Foundation::{COLORREF, HWND, LPARAM, LRESULT, POINT, RECT, SIZE, WPARAM};
use windows::Win32::Graphics::Gdi::{
    CreateCompatibleDC, CreateDIBSection, DeleteDC, DeleteObject, SelectObject, AC_SRC_ALPHA,
    AC_SRC_OVER, BITMAPINFO, BITMAPINFOHEADER, BI_RGB, BLENDFUNCTION, DIB_RGB_COLORS, HBITMAP,
    HDC,
};
use windows::Win32::System::LibraryLoader::GetModuleHandleW;
use windows::Win32::UI::Input::KeyboardAndMouse::{
    ReleaseCapture, VK_0, VK_1, VK_2, VK_3, VK_4, VK_5, VK_6, VK_7, VK_8, VK_9, VK_A, VK_ADD,
    VK_B, VK_BACK, VK_C, VK_CAPITAL, VK_D, VK_DECIMAL, VK_DELETE, VK_DIVIDE, VK_DOWN, VK_E,
    VK_END, VK_ESCAPE, VK_F, VK_F1, VK_F10, VK_F11, VK_F12, VK_F2, VK_F3, VK_F4, VK_F5, VK_F6,
    VK_F7, VK_F8, VK_F9, VK_G, VK_H, VK_HOME, VK_I, VK_INSERT, VK_J, VK_K, VK_L, VK_LCONTROL,
    VK_LEFT, VK_LMENU, VK_LSHIFT, VK_LWIN, VK_M, VK_MULTIPLY, VK_N, VK_NEXT, VK_NUMLOCK,
    VK_NUMPAD0, VK_NUMPAD1, VK_NUMPAD2, VK_NUMPAD3, VK_NUMPAD4, VK_NUMPAD5, VK_NUMPAD6,
    VK_NUMPAD7, VK_NUMPAD8, VK_NUMPAD9, VK_O, VK_OEM_1, VK_OEM_2, VK_OEM_3, VK_OEM_4, VK_OEM_5,
    VK_OEM_6, VK_OEM_7, VK_OEM_COMMA, VK_OEM_MINUS, VK_OEM_PERIOD, VK_OEM_PLUS, VK_P, VK_PRIOR,
    VK_Q, VK_R, VK_RCONTROL, VK_RETURN, VK_RIGHT, VK_RMENU, VK_RSHIFT, VK_RWIN, VK_S, VK_SPACE,
    VK_SUBTRACT, VK_T, VK_TAB, VK_U, VK_UP, VK_V, VK_W, VK_X, VK_Y, VK_Z,
};
use windows::Win32::UI::WindowsAndMessaging::{
    AppendMenuW, CallNextHookEx, CreatePopupMenu, CreateWindowExW, DefWindowProcW, DestroyMenu,
    DispatchMessageW, GetCursorPos, GetMessageW, GetWindowLongPtrW, PostMessageW, PostQuitMessage,
    RegisterClassW, SendMessageW, SetForegroundWindow, SetTimer, SetWindowLongPtrW, SetWindowPos,
    SetWindowsHookExW, SystemParametersInfoW, TrackPopupMenu, TranslateMessage,
    UnhookWindowsHookEx, UpdateLayeredWindow, GWLP_USERDATA, HHOOK, HTCAPTION, HWND_NOTOPMOST,
    HWND_TOPMOST, KBDLLHOOKSTRUCT, KF_UP, MF_CHECKED, MF_SEPARATOR, MF_STRING, MF_UNCHECKED, MSG,
    SPI_GETWORKAREA, SWP_NOMOVE, SWP_NOSIZE, TPM_RIGHTBUTTON, ULW_ALPHA, WH_KEYBOARD_LL,
    WM_APP, WM_COMMAND, WM_DESTROY, WM_KEYDOWN, WM_KEYUP, WM_LBUTTONDOWN, WM_MOUSEWHEEL,
    WM_NCLBUTTONDOWN, WM_RBUTTONUP, WM_SYSKEYDOWN, WM_SYSKEYUP, WM_TIMER, WNDCLASSW,
    WS_EX_LAYERED, WS_EX_TOOLWINDOW, WS_EX_TOPMOST, WS_POPUP, WS_VISIBLE,
};

const IDLE_PNG: &[u8] = include_bytes!("../assets/kuromi_idle.png");
const RIGHT_HIT_PNG: &[u8] = include_bytes!("../assets/kuromi_right_hit.png");
const LEFT_HIT_PNG: &[u8] = include_bytes!("../assets/kuromi_left_hit.png");

const DEFAULT_SIZE: u32 = 256;
const MIN_SIZE: u32 = 128;
const MAX_SIZE: u32 = 512;
const SIZE_STEP: i32 = 32;

const WM_APP_KEYDOWN: u32 = WM_APP + 1;
const WM_APP_KEYUP: u32 = WM_APP + 2;
const TIMER_RELEASE_ID: usize = 1;
const RELEASE_HOLD_MS: u32 = 80;

const CMD_ALWAYS_ON_TOP: usize = 1001;
const CMD_SIZE_SMALL: usize = 1002;
const CMD_SIZE_MEDIUM: usize = 1003;
const CMD_SIZE_LARGE: usize = 1004;
const CMD_EXIT: usize = 1005;

static HOOK_TARGET_HWND: AtomicIsize = AtomicIsize::new(0);

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Pose {
    Idle,
    /// Kuromi's right paw (viewer's left side) tapping the left side of the keyboard.
    RightHand,
    /// Kuromi's left paw (viewer's right side) tapping the right side of the keyboard.
    LeftHand,
}

struct SpriteSet {
    idle_src: DynamicImage,
    right_src: DynamicImage,
    left_src: DynamicImage,
    size: u32,
    idle_bgra: Vec<u8>,
    right_bgra: Vec<u8>,
    left_bgra: Vec<u8>,
}

impl SpriteSet {
    fn load(initial_size: u32) -> Result<Self, image::ImageError> {
        let idle_src = image::load_from_memory_with_format(IDLE_PNG, ImageFormat::Png)?;
        let right_src = image::load_from_memory_with_format(RIGHT_HIT_PNG, ImageFormat::Png)?;
        let left_src = image::load_from_memory_with_format(LEFT_HIT_PNG, ImageFormat::Png)?;

        let mut set = Self {
            idle_src,
            right_src,
            left_src,
            size: 0,
            idle_bgra: Vec::new(),
            right_bgra: Vec::new(),
            left_bgra: Vec::new(),
        };
        set.resize(initial_size);
        Ok(set)
    }

    fn resize(&mut self, new_size: u32) {
        let clamped = new_size.clamp(MIN_SIZE, MAX_SIZE);
        if clamped == self.size && !self.idle_bgra.is_empty() {
            return;
        }
        self.size = clamped;
        self.idle_bgra = rgba_to_premultiplied_bgra(
            &self
                .idle_src
                .resize_exact(clamped, clamped, FilterType::Nearest)
                .to_rgba8(),
        );
        self.right_bgra = rgba_to_premultiplied_bgra(
            &self
                .right_src
                .resize_exact(clamped, clamped, FilterType::Nearest)
                .to_rgba8(),
        );
        self.left_bgra = rgba_to_premultiplied_bgra(
            &self
                .left_src
                .resize_exact(clamped, clamped, FilterType::Nearest)
                .to_rgba8(),
        );
    }

    fn frame_bytes(&self, pose: Pose) -> &[u8] {
        match pose {
            Pose::Idle => &self.idle_bgra,
            Pose::RightHand => &self.right_bgra,
            Pose::LeftHand => &self.left_bgra,
        }
    }
}

/// Converts an RGBA8 image into premultiplied BGRA bytes expected by Win32 `UpdateLayeredWindow`.
fn rgba_to_premultiplied_bgra(img: &RgbaImage) -> Vec<u8> {
    let raw = img.as_raw();
    let mut out = Vec::with_capacity(raw.len());
    for px in raw.chunks_exact(4) {
        let r = px[0] as u16;
        let g = px[1] as u16;
        let b = px[2] as u16;
        let a = px[3] as u16;
        let pr = ((r * a) / 255) as u8;
        let pg = ((g * a) / 255) as u8;
        let pb = ((b * a) / 255) as u8;
        out.push(pb);
        out.push(pg);
        out.push(pr);
        out.push(a as u8);
    }
    out
}

/// Maps a Windows virtual-key code to the paw Kuromi should use.
/// Left-hand keyboard keys map to `Pose::RightHand` (viewer's left side),
/// right-hand keyboard keys map to `Pose::LeftHand` (viewer's right side),
/// and Spacebar alternates paws.
fn classify_key(vk: u32, space_toggle: &mut bool) -> Pose {
    if vk == VK_SPACE.0 as u32 {
        *space_toggle = !*space_toggle;
        return if *space_toggle {
            Pose::RightHand
        } else {
            Pose::LeftHand
        };
    }

    let is_left_keyboard = matches!(
        vk as u16,
        x if x == VK_ESCAPE.0
            || x == VK_TAB.0
            || x == VK_CAPITAL.0
            || x == VK_LSHIFT.0
            || x == VK_LCONTROL.0
            || x == VK_LMENU.0
            || x == VK_LWIN.0
            || x == VK_OEM_3.0
            || x == VK_1.0
            || x == VK_2.0
            || x == VK_3.0
            || x == VK_4.0
            || x == VK_5.0
            || x == VK_Q.0
            || x == VK_W.0
            || x == VK_E.0
            || x == VK_R.0
            || x == VK_T.0
            || x == VK_A.0
            || x == VK_S.0
            || x == VK_D.0
            || x == VK_F.0
            || x == VK_G.0
            || x == VK_Z.0
            || x == VK_X.0
            || x == VK_C.0
            || x == VK_V.0
            || x == VK_B.0
            || x == VK_F1.0
            || x == VK_F2.0
            || x == VK_F3.0
            || x == VK_F4.0
            || x == VK_F5.0
            || x == VK_F6.0
    );

    if is_left_keyboard {
        Pose::RightHand
    } else {
        let _ = (
            VK_6, VK_7, VK_8, VK_9, VK_0, VK_Y, VK_U, VK_I, VK_O, VK_P, VK_H, VK_J, VK_K, VK_L,
            VK_N, VK_M, VK_RETURN, VK_BACK, VK_RSHIFT, VK_RCONTROL, VK_RMENU, VK_RWIN, VK_F7,
            VK_F8, VK_F9, VK_F10, VK_F11, VK_F12, VK_OEM_MINUS, VK_OEM_PLUS, VK_OEM_4, VK_OEM_6,
            VK_OEM_5, VK_OEM_1, VK_OEM_7, VK_OEM_COMMA, VK_OEM_PERIOD, VK_OEM_2, VK_INSERT,
            VK_DELETE, VK_HOME, VK_END, VK_PRIOR, VK_NEXT, VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT,
            VK_NUMLOCK, VK_DIVIDE, VK_MULTIPLY, VK_SUBTRACT, VK_ADD, VK_DECIMAL, VK_NUMPAD0,
            VK_NUMPAD1, VK_NUMPAD2, VK_NUMPAD3, VK_NUMPAD4, VK_NUMPAD5, VK_NUMPAD6, VK_NUMPAD7,
            VK_NUMPAD8, VK_NUMPAD9,
        );
        Pose::LeftHand
    }
}

struct AppState {
    sprites: SpriteSet,
    pose: Pose,
    pressed_keys: HashSet<u32>,
    space_toggle: bool,
    always_on_top: bool,
    hook: HHOOK,
}

impl AppState {
    fn new(sprites: SpriteSet) -> Self {
        Self {
            sprites,
            pose: Pose::Idle,
            pressed_keys: HashSet::new(),
            space_toggle: false,
            always_on_top: true,
            hook: HHOOK::default(),
        }
    }
}

fn render_layered_window(hwnd: HWND, state: &AppState) {
    let size = state.sprites.size as i32;
    let bgra = state.sprites.frame_bytes(state.pose);

    unsafe {
        let mem_dc: HDC = CreateCompatibleDC(None);
        if mem_dc.is_invalid() {
            return;
        }

        let bmi = BITMAPINFO {
            bmiHeader: BITMAPINFOHEADER {
                biSize: std::mem::size_of::<BITMAPINFOHEADER>() as u32,
                biWidth: size,
                // Negative height defines a top-down DIB so pixels render right-side up.
                biHeight: -size,
                biPlanes: 1,
                biBitCount: 32,
                biCompression: BI_RGB.0,
                ..Default::default()
            },
            ..Default::default()
        };

        let mut bits_ptr: *mut std::ffi::c_void = std::ptr::null_mut();
        let Ok(hbmp): Result<HBITMAP, _> = CreateDIBSection(mem_dc, &bmi, DIB_RGB_COLORS, &mut bits_ptr, None, 0) else {
            let _ = DeleteDC(mem_dc);
            return;
        };

        if !bits_ptr.is_null() {
            copy_nonoverlapping(bgra.as_ptr(), bits_ptr as *mut u8, bgra.len());
        }

        let old_obj = SelectObject(mem_dc, hbmp);
        let wnd_size = SIZE { cx: size, cy: size };
        let pt_src = POINT { x: 0, y: 0 };
        let blend = BLENDFUNCTION {
            BlendOp: AC_SRC_OVER as u8,
            BlendFlags: 0,
            SourceConstantAlpha: 255,
            AlphaFormat: AC_SRC_ALPHA as u8,
        };

        let _ = UpdateLayeredWindow(
            hwnd,
            None,
            None,
            Some(&wnd_size),
            mem_dc,
            Some(&pt_src),
            COLORREF(0),
            Some(&blend),
            ULW_ALPHA,
        );

        SelectObject(mem_dc, old_obj);
        let _ = DeleteObject(hbmp);
        let _ = DeleteDC(mem_dc);
    }
}

fn apply_resize(hwnd: HWND, state: &mut AppState, new_size: u32) {
    let clamped = new_size.clamp(MIN_SIZE, MAX_SIZE);
    if clamped == state.sprites.size {
        return;
    }
    state.sprites.resize(clamped);
    unsafe {
        let _ = SetWindowPos(
            hwnd,
            None,
            0,
            0,
            clamped as i32,
            clamped as i32,
            SWP_NOMOVE | windows::Win32::UI::WindowsAndMessaging::SWP_NOZORDER,
        );
    }
    render_layered_window(hwnd, state);
}

fn show_context_menu(hwnd: HWND, state: &AppState) {
    unsafe {
        let Ok(menu) = CreatePopupMenu() else {
            return;
        };

        let top_flags = MF_STRING | if state.always_on_top { MF_CHECKED } else { MF_UNCHECKED };
        let _ = AppendMenuW(menu, top_flags, CMD_ALWAYS_ON_TOP, w!("Always on Top"));
        let _ = AppendMenuW(menu, MF_SEPARATOR, 0, PCWSTR::null());

        let s_flags = MF_STRING | if state.sprites.size == 192 { MF_CHECKED } else { MF_UNCHECKED };
        let m_flags = MF_STRING | if state.sprites.size == 256 { MF_CHECKED } else { MF_UNCHECKED };
        let l_flags = MF_STRING | if state.sprites.size == 384 { MF_CHECKED } else { MF_UNCHECKED };
        let _ = AppendMenuW(menu, s_flags, CMD_SIZE_SMALL, w!("Size: Small (192px)"));
        let _ = AppendMenuW(menu, m_flags, CMD_SIZE_MEDIUM, w!("Size: Medium (256px)"));
        let _ = AppendMenuW(menu, l_flags, CMD_SIZE_LARGE, w!("Size: Large (384px)"));

        let _ = AppendMenuW(menu, MF_SEPARATOR, 0, PCWSTR::null());
        let _ = AppendMenuW(menu, MF_STRING, CMD_EXIT, w!("Exit"));

        let mut pt = POINT::default();
        let _ = GetCursorPos(&mut pt);
        let _ = SetForegroundWindow(hwnd);
        let _ = TrackPopupMenu(menu, TPM_RIGHTBUTTON, pt.x, pt.y, 0, hwnd, None);
        let _ = DestroyMenu(menu);
    }
}

unsafe extern "system" fn ll_keyboard_proc(code: i32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    if code >= 0 {
        let target = HOOK_TARGET_HWND.load(Ordering::Relaxed);
        if target != 0 {
            let kb = &*(lparam.0 as *const KBDLLHOOKSTRUCT);
            let msg = wparam.0 as u32;
            let is_up = msg == WM_KEYUP || msg == WM_SYSKEYUP || (kb.flags.0 & KF_UP) != 0;
            let is_down = msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN;

            if is_up {
                let _ = PostMessageW(
                    HWND(target as *mut _),
                    WM_APP_KEYUP,
                    WPARAM(kb.vkCode as usize),
                    LPARAM(0),
                );
            } else if is_down {
                let _ = PostMessageW(
                    HWND(target as *mut _),
                    WM_APP_KEYDOWN,
                    WPARAM(kb.vkCode as usize),
                    LPARAM(0),
                );
            }
        }
    }
    CallNextHookEx(None, code, wparam, lparam)
}

unsafe extern "system" fn wnd_proc(
    hwnd: HWND,
    msg: u32,
    wparam: WPARAM,
    lparam: LPARAM,
) -> LRESULT {
    let ptr = GetWindowLongPtrW(hwnd, GWLP_USERDATA) as *const RefCell<AppState>;
    if ptr.is_null() {
        return DefWindowProcW(hwnd, msg, wparam, lparam);
    }

    let state_cell = &*ptr;

    match msg {
        WM_APP_KEYDOWN => {
            let vk = wparam.0 as u32;
            let mut state = state_cell.borrow_mut();
            if state.pressed_keys.insert(vk) {
                let next_pose = classify_key(vk, &mut state.space_toggle);
                state.pose = next_pose;
                render_layered_window(hwnd, &state);
                let _ = SetTimer(hwnd, TIMER_RELEASE_ID, RELEASE_HOLD_MS, None);
            }
            LRESULT(0)
        }
        WM_APP_KEYUP => {
            let vk = wparam.0 as u32;
            let mut state = state_cell.borrow_mut();
            state.pressed_keys.remove(&vk);
            if state.pressed_keys.is_empty() {
                let _ = SetTimer(hwnd, TIMER_RELEASE_ID, RELEASE_HOLD_MS, None);
            }
            LRESULT(0)
        }
        WM_TIMER => {
            if wparam.0 == TIMER_RELEASE_ID {
                let mut state = state_cell.borrow_mut();
                if state.pressed_keys.is_empty() && state.pose != Pose::Idle {
                    state.pose = Pose::Idle;
                    render_layered_window(hwnd, &state);
                }
            }
            LRESULT(0)
        }
        WM_LBUTTONDOWN => {
            let _ = ReleaseCapture();
            let _ = SendMessageW(hwnd, WM_NCLBUTTONDOWN, WPARAM(HTCAPTION as usize), LPARAM(0));
            LRESULT(0)
        }
        WM_MOUSEWHEEL => {
            let delta = ((wparam.0 >> 16) as i16) as i32;
            let mut state = state_cell.borrow_mut();
            let cur = state.sprites.size as i32;
            let next = if delta > 0 { cur + SIZE_STEP } else { cur - SIZE_STEP };
            apply_resize(hwnd, &mut state, next.max(MIN_SIZE as i32) as u32);
            LRESULT(0)
        }
        WM_RBUTTONUP => {
            let state = state_cell.borrow();
            show_context_menu(hwnd, &state);
            LRESULT(0)
        }
        WM_COMMAND => {
            let cmd = wparam.0 & 0xFFFF;
            match cmd {
                CMD_ALWAYS_ON_TOP => {
                    let mut state = state_cell.borrow_mut();
                    state.always_on_top = !state.always_on_top;
                    let insert_after = if state.always_on_top {
                        HWND_TOPMOST
                    } else {
                        HWND_NOTOPMOST
                    };
                    let _ = SetWindowPos(hwnd, insert_after, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE);
                }
                CMD_SIZE_SMALL => {
                    let mut state = state_cell.borrow_mut();
                    apply_resize(hwnd, &mut state, 192);
                }
                CMD_SIZE_MEDIUM => {
                    let mut state = state_cell.borrow_mut();
                    apply_resize(hwnd, &mut state, 256);
                }
                CMD_SIZE_LARGE => {
                    let mut state = state_cell.borrow_mut();
                    apply_resize(hwnd, &mut state, 384);
                }
                CMD_EXIT => {
                    PostQuitMessage(0);
                }
                _ => {}
            }
            LRESULT(0)
        }
        WM_DESTROY => {
            let hook = state_cell.borrow().hook;
            if !hook.is_invalid() {
                let _ = UnhookWindowsHookEx(hook);
            }
            HOOK_TARGET_HWND.store(0, Ordering::Relaxed);
            PostQuitMessage(0);
            LRESULT(0)
        }
        _ => DefWindowProcW(hwnd, msg, wparam, lparam),
    }
}

fn main() -> windows::core::Result<()> {
    let sprites = SpriteSet::load(DEFAULT_SIZE).expect("Failed to decode embedded Kuromi PNGs");
    let state = Box::new(RefCell::new(AppState::new(sprites)));
    let state_ptr = Box::into_raw(state);

    unsafe {
        let hmodule = GetModuleHandleW(None)?;
        let hinstance = windows::Win32::Foundation::HINSTANCE(hmodule.0);
        let class_name = w!("TaskTapperKuromiWindow");

        let wc = WNDCLASSW {
            lpfnWndProc: Some(wnd_proc),
            hInstance: hinstance,
            lpszClassName: class_name,
            ..Default::default()
        };
        RegisterClassW(&wc);

        let mut work_area = RECT::default();
        let _ = SystemParametersInfoW(
            SPI_GETWORKAREA,
            0,
            Some(&mut work_area as *mut RECT as *mut std::ffi::c_void),
            Default::default(),
        );

        let size = DEFAULT_SIZE as i32;
        let x = (work_area.right - size - 24).max(work_area.left);
        let y = (work_area.bottom - size - 8).max(work_area.top);

        let hwnd = CreateWindowExW(
            WS_EX_LAYERED | WS_EX_TOPMOST | WS_EX_TOOLWINDOW,
            class_name,
            w!("Task-Tapper"),
            WS_POPUP | WS_VISIBLE,
            x,
            y,
            size,
            size,
            None,
            None,
            hinstance,
            None,
        )?;

        SetWindowLongPtrW(hwnd, GWLP_USERDATA, state_ptr as isize);
        HOOK_TARGET_HWND.store(hwnd.0 as isize, Ordering::Relaxed);

        let hook = SetWindowsHookExW(WH_KEYBOARD_LL, Some(ll_keyboard_proc), None, 0)?;
        (*state_ptr).borrow_mut().hook = hook;

        render_layered_window(hwnd, &(*state_ptr).borrow());

        let mut msg = MSG::default();
        while GetMessageW(&mut msg, None, 0, 0).as_bool() {
            let _ = TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }

        drop(Box::from_raw(state_ptr));
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use image::Rgba;

    #[test]
    fn embedded_pngs_decode_with_matching_dimensions() {
        let idle = image::load_from_memory_with_format(IDLE_PNG, ImageFormat::Png).unwrap();
        let right = image::load_from_memory_with_format(RIGHT_HIT_PNG, ImageFormat::Png).unwrap();
        let left = image::load_from_memory_with_format(LEFT_HIT_PNG, ImageFormat::Png).unwrap();

        assert_eq!(idle.width(), idle.height());
        assert_eq!((idle.width(), idle.height()), (right.width(), right.height()));
        assert_eq!((idle.width(), idle.height()), (left.width(), left.height()));
    }

    #[test]
    fn premultiplied_bgra_zeroes_transparent_and_swaps_rb() {
        let mut img = RgbaImage::new(2, 1);
        img.put_pixel(0, 0, Rgba([255, 128, 64, 0]));
        img.put_pixel(1, 0, Rgba([200, 100, 50, 255]));

        let bgra = rgba_to_premultiplied_bgra(&img);
        assert_eq!(&bgra[0..4], &[0, 0, 0, 0]);
        assert_eq!(&bgra[4..8], &[50, 100, 200, 255]);
    }

    #[test]
    fn key_classification_maps_sides_and_alternates_space() {
        let mut toggle = false;
        assert_eq!(classify_key(VK_A.0 as u32, &mut toggle), Pose::RightHand);
        assert_eq!(classify_key(VK_L.0 as u32, &mut toggle), Pose::LeftHand);
        assert_eq!(classify_key(VK_SPACE.0 as u32, &mut toggle), Pose::RightHand);
        assert_eq!(classify_key(VK_SPACE.0 as u32, &mut toggle), Pose::LeftHand);
    }
}
