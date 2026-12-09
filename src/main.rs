#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::cell::RefCell;
use std::collections::HashSet;
use std::fs;
use std::path::PathBuf;
use std::ptr::copy_nonoverlapping;
use std::sync::atomic::{AtomicIsize, Ordering};

use image::imageops::FilterType;
use image::{DynamicImage, ImageFormat, RgbaImage};
use windows::core::{w, HSTRING, PCWSTR};
use windows::Win32::Foundation::{COLORREF, HWND, LPARAM, LRESULT, POINT, RECT, SIZE, TRUE, WPARAM};
use windows::Win32::Graphics::Gdi::{
    CreateBitmap, CreateCompatibleDC, CreateDIBSection, DeleteDC, DeleteObject, SelectObject,
    AC_SRC_ALPHA, AC_SRC_OVER, BITMAPINFO, BITMAPINFOHEADER, BI_RGB, BLENDFUNCTION, DIB_RGB_COLORS,
    HBITMAP, HDC,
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
use windows::Win32::UI::Shell::{
    Shell_NotifyIconW, NIF_ICON, NIF_MESSAGE, NIF_TIP, NIM_ADD, NIM_DELETE, NOTIFYICONDATAW,
};
use windows::Win32::UI::WindowsAndMessaging::{
    AppendMenuW, CallNextHookEx, CreateIconIndirect, CreatePopupMenu, CreateWindowExW,
    DefWindowProcW, DestroyIcon, DestroyMenu, DispatchMessageW, GetCursorPos, GetMessageW,
    GetWindowLongPtrW, PostMessageW, PostQuitMessage, RegisterClassW, SendMessageW,
    SetForegroundWindow, SetTimer, SetWindowLongPtrW, SetWindowPos, SetWindowsHookExW,
    ShowWindow, SystemParametersInfoW, TrackPopupMenu, TranslateMessage, UnhookWindowsHookEx,
    UpdateLayeredWindow, GWLP_USERDATA, HHOOK, HICON, HTCAPTION, HWND_NOTOPMOST, HWND_TOPMOST,
    ICONINFO, KBDLLHOOKSTRUCT, KF_UP, MF_CHECKED, MF_DISABLED, MF_GRAYED, MF_SEPARATOR, MF_STRING,
    MF_UNCHECKED, MSG, SPI_GETWORKAREA, SWP_NOMOVE, SWP_NOSIZE, SWP_NOZORDER, SW_HIDE, SW_SHOW,
    TPM_RIGHTBUTTON, ULW_ALPHA, WH_KEYBOARD_LL, WH_MOUSE_LL, WM_APP, WM_COMMAND, WM_CONTEXTMENU,
    WM_DESTROY, WM_KEYDOWN, WM_KEYUP, WM_LBUTTONDBLCLK, WM_LBUTTONDOWN, WM_LBUTTONUP,
    WM_MBUTTONDOWN, WM_MBUTTONUP, WM_MOUSEWHEEL, WM_NCLBUTTONDOWN, WM_RBUTTONDOWN, WM_RBUTTONUP,
    WM_SYSKEYDOWN, WM_SYSKEYUP, WM_TIMER, WM_XBUTTONDOWN, WM_XBUTTONUP, WNDCLASSW,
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
const WM_APP_MOUSEDOWN: u32 = WM_APP + 3;
const WM_APP_MOUSEUP: u32 = WM_APP + 4;
const WM_APP_TRAY: u32 = WM_APP + 5;

const TIMER_RELEASE_ID: usize = 1;
const RELEASE_HOLD_MS: u32 = 80;
const TRAY_ICON_ID: u32 = 1;

// Synthetic input IDs for mouse buttons so they don't collide with Win32 VK_* codes (0..=255).
const INPUT_MOUSE_LEFT: u32 = 0x10001;
const INPUT_MOUSE_RIGHT: u32 = 0x10002;
const INPUT_MOUSE_MIDDLE: u32 = 0x10003;
const INPUT_MOUSE_X: u32 = 0x10004;

const CMD_COUNT_HEADER: usize = 1000;
const CMD_ALWAYS_ON_TOP: usize = 1001;
const CMD_SIZE_SMALL: usize = 1002;
const CMD_SIZE_MEDIUM: usize = 1003;
const CMD_SIZE_LARGE: usize = 1004;
const CMD_EXIT: usize = 1005;
const CMD_TOGGLE_VISIBLE: usize = 1006;
const CMD_TOGGLE_COUNTER: usize = 1007;
const CMD_RESET_COUNTER: usize = 1008;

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

/// Maps a synthetic mouse button ID to the paw Kuromi should use.
fn classify_mouse_button(input_id: u32, toggle: &mut bool) -> Pose {
    match input_id {
        INPUT_MOUSE_LEFT => Pose::RightHand,
        INPUT_MOUSE_RIGHT => Pose::LeftHand,
        _ => {
            *toggle = !*toggle;
            if *toggle {
                Pose::RightHand
            } else {
                Pose::LeftHand
            }
        }
    }
}

fn count_file_path() -> Option<PathBuf> {
    std::env::var_os("APPDATA")
        .map(PathBuf::from)
        .map(|p| p.join("Task-Tapper").join("count.txt"))
}

fn load_tap_count() -> u64 {
    let Some(path) = count_file_path() else {
        return 0;
    };
    fs::read_to_string(path)
        .ok()
        .and_then(|s| s.trim().parse::<u64>().ok())
        .unwrap_or(0)
}

fn save_tap_count(count: u64) {
    let Some(path) = count_file_path() else {
        return;
    };
    if let Some(parent) = path.parent() {
        let _ = fs::create_dir_all(parent);
    }
    let _ = fs::write(path, count.to_string());
}

fn format_count(n: u64) -> String {
    let s = n.to_string();
    let mut out = String::with_capacity(s.len() + s.len() / 3);
    for (idx, ch) in s.chars().rev().enumerate() {
        if idx > 0 && idx % 3 == 0 {
            out.push(',');
        }
        out.push(ch);
    }
    out.chars().rev().collect()
}

fn glyph_5x7(ch: char) -> [u8; 7] {
    match ch {
        '0' => [0b01110, 0b10001, 0b10011, 0b10101, 0b11001, 0b10001, 0b01110],
        '1' => [0b00100, 0b01100, 0b00100, 0b00100, 0b00100, 0b00100, 0b01110],
        '2' => [0b01110, 0b10001, 0b00001, 0b00110, 0b01000, 0b10000, 0b11111],
        '3' => [0b11110, 0b00001, 0b00001, 0b01110, 0b00001, 0b00001, 0b11110],
        '4' => [0b00010, 0b00110, 0b01010, 0b10010, 0b11111, 0b00010, 0b00010],
        '5' => [0b11111, 0b10000, 0b11110, 0b00001, 0b00001, 0b10001, 0b01110],
        '6' => [0b00110, 0b01000, 0b10000, 0b11110, 0b10001, 0b10001, 0b01110],
        '7' => [0b11111, 0b00001, 0b00010, 0b00100, 0b01000, 0b01000, 0b01000],
        '8' => [0b01110, 0b10001, 0b10001, 0b01110, 0b10001, 0b10001, 0b01110],
        '9' => [0b01110, 0b10001, 0b10001, 0b01111, 0b00001, 0b00010, 0b01100],
        ',' => [0b00000, 0b00000, 0b00000, 0b00000, 0b00110, 0b00110, 0b01100],
        _ => [0; 7],
    }
}

#[inline]
fn put_premul_px(buf: &mut [u8], size: u32, x: i32, y: i32, r: u8, g: u8, b: u8, a: u8) {
    if x < 0 || y < 0 || x >= size as i32 || y >= size as i32 {
        return;
    }
    let idx = ((y as u32 * size + x as u32) * 4) as usize;
    let a16 = a as u16;
    buf[idx] = ((b as u16 * a16) / 255) as u8;
    buf[idx + 1] = ((g as u16 * a16) / 255) as u8;
    buf[idx + 2] = ((r as u16 * a16) / 255) as u8;
    buf[idx + 3] = a;
}

/// Draws a crisp Kuromi-themed pixel-art counter pill centered below the keyboard.
fn draw_counter_overlay(bgra: &mut [u8], size: u32, count: u64) {
    let text = format_count(count);
    let scale: i32 = if size < 224 {
        1
    } else if size < 384 {
        2
    } else {
        3
    };

    let chars: Vec<char> = text.chars().collect();
    let glyph_w = 5 * scale;
    let glyph_h = 7 * scale;
    let char_gap = scale;
    let text_w = (chars.len() as i32) * glyph_w + ((chars.len() as i32 - 1).max(0)) * char_gap;

    let pad_x = 4 * scale;
    let pad_y = 2 * scale;
    let border = scale;
    let box_w = text_w + pad_x * 2 + border * 2;
    let box_h = glyph_h + pad_y * 2 + border * 2;

    let start_x = ((size as i32) - box_w) / 2;
    let start_y = (size as i32) - box_h - 2;

    for dy in 0..box_h {
        for dx in 0..box_w {
            let is_border =
                dx < border || dx >= box_w - border || dy < border || dy >= box_h - border;
            if is_border {
                // Dark purple-black Kuromi outline
                put_premul_px(bgra, size, start_x + dx, start_y + dy, 42, 33, 53, 255);
            } else {
                // Deep charcoal-plum fill
                put_premul_px(bgra, size, start_x + dx, start_y + dy, 30, 24, 40, 235);
            }
        }
    }

    let mut cur_x = start_x + border + pad_x;
    let text_y = start_y + border + pad_y;
    for ch in chars {
        let rows = glyph_5x7(ch);
        for (ry, row_bits) in rows.iter().enumerate() {
            for rx in 0..5 {
                if (row_bits >> (4 - rx)) & 1 == 1 {
                    for sy in 0..scale {
                        for sx in 0..scale {
                            put_premul_px(
                                bgra,
                                size,
                                cur_x + (rx as i32) * scale + sx,
                                text_y + (ry as i32) * scale + sy,
                                255,
                                214,
                                235,
                                255,
                            );
                        }
                    }
                }
            }
        }
        cur_x += glyph_w + char_gap;
    }
}

fn create_tray_icon(idle_src: &DynamicImage) -> windows::core::Result<HICON> {
    let head = idle_src
        .crop_imm(192, 150, 640, 640)
        .resize_exact(32, 32, FilterType::Nearest)
        .to_rgba8();
    let bgra = rgba_to_premultiplied_bgra(&head);

    unsafe {
        let mem_dc = CreateCompatibleDC(None);
        let bmi = BITMAPINFO {
            bmiHeader: BITMAPINFOHEADER {
                biSize: std::mem::size_of::<BITMAPINFOHEADER>() as u32,
                biWidth: 32,
                biHeight: -32,
                biPlanes: 1,
                biBitCount: 32,
                biCompression: BI_RGB.0,
                ..Default::default()
            },
            ..Default::default()
        };

        let mut bits_ptr: *mut std::ffi::c_void = std::ptr::null_mut();
        let color_bmp = CreateDIBSection(mem_dc, &bmi, DIB_RGB_COLORS, &mut bits_ptr, None, 0)?;
        if !bits_ptr.is_null() {
            copy_nonoverlapping(bgra.as_ptr(), bits_ptr as *mut u8, bgra.len());
        }

        let mask_bmp = CreateBitmap(32, 32, 1, 1, None);
        let info = ICONINFO {
            fIcon: TRUE,
            xHotspot: 0,
            yHotspot: 0,
            hbmMask: mask_bmp,
            hbmColor: color_bmp,
        };
        let icon = CreateIconIndirect(&info)?;

        let _ = DeleteObject(color_bmp);
        let _ = DeleteObject(mask_bmp);
        let _ = DeleteDC(mem_dc);
        Ok(icon)
    }
}

fn make_notify_icon_data(hwnd: HWND, icon: HICON) -> NOTIFYICONDATAW {
    let mut nid = NOTIFYICONDATAW {
        cbSize: std::mem::size_of::<NOTIFYICONDATAW>() as u32,
        hWnd: hwnd,
        uID: TRAY_ICON_ID,
        uFlags: NIF_ICON | NIF_MESSAGE | NIF_TIP,
        uCallbackMessage: WM_APP_TRAY,
        hIcon: icon,
        ..Default::default()
    };
    let tip = "Task-Tapper (Kuromi)";
    let wide: Vec<u16> = tip.encode_utf16().chain(std::iter::once(0)).collect();
    let len = wide.len().min(nid.szTip.len());
    nid.szTip[..len].copy_from_slice(&wide[..len]);
    nid
}

struct AppState {
    sprites: SpriteSet,
    pose: Pose,
    pressed_inputs: HashSet<u32>,
    space_toggle: bool,
    always_on_top: bool,
    visible: bool,
    show_counter: bool,
    tap_count: u64,
    keyboard_hook: HHOOK,
    mouse_hook: HHOOK,
    tray_icon: HICON,
}

impl AppState {
    fn new(sprites: SpriteSet, tap_count: u64, tray_icon: HICON) -> Self {
        Self {
            sprites,
            pose: Pose::Idle,
            pressed_inputs: HashSet::new(),
            space_toggle: false,
            always_on_top: true,
            visible: true,
            show_counter: true,
            tap_count,
            keyboard_hook: HHOOK::default(),
            mouse_hook: HHOOK::default(),
            tray_icon,
        }
    }

    fn menu_snapshot(&self) -> MenuSnapshot {
        MenuSnapshot {
            tap_count: self.tap_count,
            visible: self.visible,
            show_counter: self.show_counter,
            always_on_top: self.always_on_top,
            size: self.sprites.size,
        }
    }
}

#[derive(Clone, Copy)]
struct MenuSnapshot {
    tap_count: u64,
    visible: bool,
    show_counter: bool,
    always_on_top: bool,
    size: u32,
}

fn render_layered_window(hwnd: HWND, state: &AppState) {
    let size = state.sprites.size;
    let size_i = size as i32;
    let base_bgra = state.sprites.frame_bytes(state.pose);
    let mut composed;
    let bgra: &[u8] = if state.show_counter {
        composed = base_bgra.to_vec();
        draw_counter_overlay(&mut composed, size, state.tap_count);
        &composed
    } else {
        base_bgra
    };

    unsafe {
        let mem_dc: HDC = CreateCompatibleDC(None);
        if mem_dc.is_invalid() {
            return;
        }

        let bmi = BITMAPINFO {
            bmiHeader: BITMAPINFOHEADER {
                biSize: std::mem::size_of::<BITMAPINFOHEADER>() as u32,
                biWidth: size_i,
                // Negative height defines a top-down DIB so pixels render right-side up.
                biHeight: -size_i,
                biPlanes: 1,
                biBitCount: 32,
                biCompression: BI_RGB.0,
                ..Default::default()
            },
            ..Default::default()
        };

        let mut bits_ptr: *mut std::ffi::c_void = std::ptr::null_mut();
        let Ok(hbmp): Result<HBITMAP, _> =
            CreateDIBSection(mem_dc, &bmi, DIB_RGB_COLORS, &mut bits_ptr, None, 0)
        else {
            let _ = DeleteDC(mem_dc);
            return;
        };

        if !bits_ptr.is_null() {
            copy_nonoverlapping(bgra.as_ptr(), bits_ptr as *mut u8, bgra.len());
        }

        let old_obj = SelectObject(mem_dc, hbmp);
        let wnd_size = SIZE {
            cx: size_i,
            cy: size_i,
        };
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

fn apply_resize(hwnd: HWND, state_cell: &RefCell<AppState>, new_size: u32) {
    let clamped = new_size.clamp(MIN_SIZE, MAX_SIZE);
    let changed = {
        let mut state = state_cell.borrow_mut();
        if clamped == state.sprites.size {
            false
        } else {
            state.sprites.resize(clamped);
            true
        }
    };
    if !changed {
        return;
    }
    unsafe {
        let _ = SetWindowPos(
            hwnd,
            None,
            0,
            0,
            clamped as i32,
            clamped as i32,
            SWP_NOMOVE | SWP_NOZORDER,
        );
    }
    let state = state_cell.borrow();
    render_layered_window(hwnd, &state);
}

fn show_context_menu(hwnd: HWND, menu_state: MenuSnapshot) {
    unsafe {
        let Ok(menu) = CreatePopupMenu() else {
            return;
        };

        let count_label = HSTRING::from(format!("Taps: {}", format_count(menu_state.tap_count)));
        let _ = AppendMenuW(
            menu,
            MF_STRING | MF_GRAYED | MF_DISABLED,
            CMD_COUNT_HEADER,
            &count_label,
        );
        let _ = AppendMenuW(menu, MF_SEPARATOR, 0, PCWSTR::null());

        let vis_flags = MF_STRING | if menu_state.visible { MF_CHECKED } else { MF_UNCHECKED };
        let cnt_flags = MF_STRING | if menu_state.show_counter { MF_CHECKED } else { MF_UNCHECKED };
        let top_flags = MF_STRING | if menu_state.always_on_top { MF_CHECKED } else { MF_UNCHECKED };

        let _ = AppendMenuW(menu, vis_flags, CMD_TOGGLE_VISIBLE, w!("Show Kuromi"));
        let _ = AppendMenuW(menu, cnt_flags, CMD_TOGGLE_COUNTER, w!("Show Counter"));
        let _ = AppendMenuW(menu, MF_STRING, CMD_RESET_COUNTER, w!("Reset Counter"));
        let _ = AppendMenuW(menu, top_flags, CMD_ALWAYS_ON_TOP, w!("Always on Top"));
        let _ = AppendMenuW(menu, MF_SEPARATOR, 0, PCWSTR::null());

        let s_flags = MF_STRING | if menu_state.size == 192 { MF_CHECKED } else { MF_UNCHECKED };
        let m_flags = MF_STRING | if menu_state.size == 256 { MF_CHECKED } else { MF_UNCHECKED };
        let l_flags = MF_STRING | if menu_state.size == 384 { MF_CHECKED } else { MF_UNCHECKED };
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

unsafe extern "system" fn ll_mouse_proc(code: i32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    if code >= 0 {
        let target = HOOK_TARGET_HWND.load(Ordering::Relaxed);
        if target != 0 {
            let msg = wparam.0 as u32;
            let (is_down, input_id) = match msg {
                WM_LBUTTONDOWN => (Some(true), INPUT_MOUSE_LEFT),
                WM_LBUTTONUP => (Some(false), INPUT_MOUSE_LEFT),
                WM_RBUTTONDOWN => (Some(true), INPUT_MOUSE_RIGHT),
                WM_RBUTTONUP => (Some(false), INPUT_MOUSE_RIGHT),
                WM_MBUTTONDOWN => (Some(true), INPUT_MOUSE_MIDDLE),
                WM_MBUTTONUP => (Some(false), INPUT_MOUSE_MIDDLE),
                WM_XBUTTONDOWN => (Some(true), INPUT_MOUSE_X),
                WM_XBUTTONUP => (Some(false), INPUT_MOUSE_X),
                _ => (None, 0),
            };
            if let Some(down) = is_down {
                let app_msg = if down { WM_APP_MOUSEDOWN } else { WM_APP_MOUSEUP };
                let _ = PostMessageW(
                    HWND(target as *mut _),
                    app_msg,
                    WPARAM(input_id as usize),
                    LPARAM(0),
                );
            }
        }
    }
    CallNextHookEx(None, code, wparam, lparam)
}

fn record_tap(hwnd: HWND, state: &mut AppState, input_id: u32, next_pose: Pose) {
    if state.pressed_inputs.insert(input_id) {
        state.tap_count = state.tap_count.saturating_add(1);
        if state.tap_count % 25 == 0 {
            save_tap_count(state.tap_count);
        }
        state.pose = next_pose;
        render_layered_window(hwnd, state);
        unsafe {
            let _ = SetTimer(hwnd, TIMER_RELEASE_ID, RELEASE_HOLD_MS, None);
        }
    }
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
            let next_pose = classify_key(vk, &mut state.space_toggle);
            record_tap(hwnd, &mut state, vk, next_pose);
            LRESULT(0)
        }
        WM_APP_MOUSEDOWN => {
            let input_id = wparam.0 as u32;
            let mut state = state_cell.borrow_mut();
            let next_pose = classify_mouse_button(input_id, &mut state.space_toggle);
            record_tap(hwnd, &mut state, input_id, next_pose);
            LRESULT(0)
        }
        WM_APP_KEYUP | WM_APP_MOUSEUP => {
            let input_id = wparam.0 as u32;
            let mut state = state_cell.borrow_mut();
            state.pressed_inputs.remove(&input_id);
            if state.pressed_inputs.is_empty() {
                let _ = SetTimer(hwnd, TIMER_RELEASE_ID, RELEASE_HOLD_MS, None);
            }
            LRESULT(0)
        }
        WM_TIMER => {
            if wparam.0 == TIMER_RELEASE_ID {
                let mut state = state_cell.borrow_mut();
                if state.pressed_inputs.is_empty() && state.pose != Pose::Idle {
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
            let next = {
                let state = state_cell.borrow();
                let cur = state.sprites.size as i32;
                if delta > 0 {
                    cur + SIZE_STEP
                } else {
                    cur - SIZE_STEP
                }
            };
            apply_resize(hwnd, state_cell, next.max(MIN_SIZE as i32) as u32);
            LRESULT(0)
        }
        WM_RBUTTONUP => {
            let snap = state_cell.borrow().menu_snapshot();
            show_context_menu(hwnd, snap);
            LRESULT(0)
        }
        WM_APP_TRAY => {
            let event = lparam.0 as u32;
            if event == WM_RBUTTONUP || event == WM_CONTEXTMENU {
                let snap = state_cell.borrow().menu_snapshot();
                show_context_menu(hwnd, snap);
            } else if event == WM_LBUTTONUP || event == WM_LBUTTONDBLCLK {
                let visible = {
                    let mut state = state_cell.borrow_mut();
                    state.visible = !state.visible;
                    state.visible
                };
                let _ = ShowWindow(hwnd, if visible { SW_SHOW } else { SW_HIDE });
                if visible {
                    let _ = SetForegroundWindow(hwnd);
                }
            }
            LRESULT(0)
        }
        WM_COMMAND => {
            let cmd = wparam.0 & 0xFFFF;
            match cmd {
                CMD_TOGGLE_VISIBLE => {
                    let visible = {
                        let mut state = state_cell.borrow_mut();
                        state.visible = !state.visible;
                        state.visible
                    };
                    let _ = ShowWindow(hwnd, if visible { SW_SHOW } else { SW_HIDE });
                }
                CMD_TOGGLE_COUNTER => {
                    let mut state = state_cell.borrow_mut();
                    state.show_counter = !state.show_counter;
                    render_layered_window(hwnd, &state);
                }
                CMD_RESET_COUNTER => {
                    let mut state = state_cell.borrow_mut();
                    state.tap_count = 0;
                    save_tap_count(0);
                    render_layered_window(hwnd, &state);
                }
                CMD_ALWAYS_ON_TOP => {
                    let always_on_top = {
                        let mut state = state_cell.borrow_mut();
                        state.always_on_top = !state.always_on_top;
                        state.always_on_top
                    };
                    let insert_after = if always_on_top {
                        HWND_TOPMOST
                    } else {
                        HWND_NOTOPMOST
                    };
                    let _ = SetWindowPos(hwnd, insert_after, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE);
                }
                CMD_SIZE_SMALL => {
                    apply_resize(hwnd, state_cell, 192);
                }
                CMD_SIZE_MEDIUM => {
                    apply_resize(hwnd, state_cell, 256);
                }
                CMD_SIZE_LARGE => {
                    apply_resize(hwnd, state_cell, 384);
                }
                CMD_EXIT => {
                    let _ = windows::Win32::UI::WindowsAndMessaging::DestroyWindow(hwnd);
                }
                _ => {}
            }
            LRESULT(0)
        }
        WM_DESTROY => {
            let (tap_count, keyboard_hook, mouse_hook, tray_icon) = {
                let state = state_cell.borrow();
                (
                    state.tap_count,
                    state.keyboard_hook,
                    state.mouse_hook,
                    state.tray_icon,
                )
            };
            save_tap_count(tap_count);
            if !keyboard_hook.is_invalid() {
                let _ = UnhookWindowsHookEx(keyboard_hook);
            }
            if !mouse_hook.is_invalid() {
                let _ = UnhookWindowsHookEx(mouse_hook);
            }
            if !tray_icon.is_invalid() {
                let nid = make_notify_icon_data(hwnd, tray_icon);
                let _ = Shell_NotifyIconW(NIM_DELETE, &nid);
                let _ = DestroyIcon(tray_icon);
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
    let tray_icon = create_tray_icon(&sprites.idle_src)?;
    let initial_count = load_tap_count();
    let state = Box::new(RefCell::new(AppState::new(sprites, initial_count, tray_icon)));
    let state_ptr = Box::into_raw(state);

    unsafe {
        let hmodule = GetModuleHandleW(None)?;
        let hinstance = windows::Win32::Foundation::HINSTANCE(hmodule.0);
        let class_name = w!("TaskTapperKuromiWindow");

        let wc = WNDCLASSW {
            lpfnWndProc: Some(wnd_proc),
            hInstance: hinstance,
            lpszClassName: class_name,
            hIcon: tray_icon,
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

        let nid = make_notify_icon_data(hwnd, tray_icon);
        let _ = Shell_NotifyIconW(NIM_ADD, &nid);

        let kb_hook = SetWindowsHookExW(WH_KEYBOARD_LL, Some(ll_keyboard_proc), None, 0)?;
        let ms_hook = SetWindowsHookExW(WH_MOUSE_LL, Some(ll_mouse_proc), None, 0)?;
        {
            let mut s = (*state_ptr).borrow_mut();
            s.keyboard_hook = kb_hook;
            s.mouse_hook = ms_hook;
        }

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

    #[test]
    fn mouse_classification_maps_buttons_and_alternates_middle() {
        let mut toggle = false;
        assert_eq!(
            classify_mouse_button(INPUT_MOUSE_LEFT, &mut toggle),
            Pose::RightHand
        );
        assert_eq!(
            classify_mouse_button(INPUT_MOUSE_RIGHT, &mut toggle),
            Pose::LeftHand
        );
        assert_eq!(
            classify_mouse_button(INPUT_MOUSE_MIDDLE, &mut toggle),
            Pose::RightHand
        );
        assert_eq!(
            classify_mouse_button(INPUT_MOUSE_MIDDLE, &mut toggle),
            Pose::LeftHand
        );
    }

    #[test]
    fn format_count_adds_commas() {
        assert_eq!(format_count(0), "0");
        assert_eq!(format_count(42), "42");
        assert_eq!(format_count(999), "999");
        assert_eq!(format_count(1000), "1,000");
        assert_eq!(format_count(1234567), "1,234,567");
    }

    #[test]
    fn counter_overlay_draws_visible_badge_at_bottom() {
        let size = 256u32;
        let mut buf = vec![0u8; (size * size * 4) as usize];
        draw_counter_overlay(&mut buf, size, 1234);

        // Top-left corner stays completely transparent
        assert_eq!(buf[3], 0);

        // Bottom-center area has non-transparent badge pixels
        let cx = size / 2;
        let cy = size - 10;
        let idx = ((cy * size + cx) * 4) as usize;
        assert!(buf[idx + 3] > 0);
    }
}
