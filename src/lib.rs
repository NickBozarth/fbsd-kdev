#![no_std]

use core::{ffi::{c_char, c_int}, panic::PanicInfo};


unsafe extern "C" {
    pub fn uprintf(fmt: *const c_char, ...) -> c_int;

    fn panic(fmt: *const c_char, ...) -> !;
}

unsafe extern "Rust" {
    fn modevent();
}

#[unsafe(no_mangle)]
pub extern "C" fn raw_modevent() {

}



#[unsafe(no_mangle)]
pub extern "C" fn rust_hello_load() {
    unsafe { uprintf("hello\n\0".as_ptr() as *const c_char); }
}


#[panic_handler]
fn panic_handler(info: &PanicInfo) -> ! {
    if let Some(location) = info.location() {
        unsafe {
            panic(
                "Panic in kmod from Rust at %s:%u:%u\0".as_ptr() as *const c_char,
                location.file().as_ptr() as *const c_char,
                location.line(),
                location.column()
            );
        }
    } else {
        unsafe {
            panic("Panic in kmod from Rust (unknown location)".as_ptr() as *const c_char);
        }
    }
}
