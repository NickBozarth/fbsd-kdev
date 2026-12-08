#![no_std]

use core::ffi::{c_char, c_int};


unsafe extern "C" {
    pub fn uprintf(fmt: *const c_char, ...) -> c_int;
}


#[unsafe(no_mangle)]
pub extern "C" fn rust_hello_load() {
    unsafe { uprintf("hello\n\0".as_ptr() as *const c_char); }
}
