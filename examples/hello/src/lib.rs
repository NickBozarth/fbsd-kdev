#![no_std]

use core::{ffi::{c_char, c_int, c_void}, panic::PanicInfo};

unsafe extern "C" {
    pub fn uprintf(fmt: *const c_char, ...) -> c_int;
}

#[unsafe(no_mangle)]
pub extern "Rust" fn modevent() {
    unsafe { uprintf("goodbye\n\0".as_ptr() as *const c_char); }
}


#[panic_handler]
fn panic_handler(info: &PanicInfo) -> ! {
    loop {}
}
