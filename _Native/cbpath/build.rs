fn main() {
    println!("cargo:rustc-link-search=native=C:/Program Files (x86)/BYOND/byondapi");
    println!("cargo:rustc-link-lib=dylib=byondapi");
}
