echo cargo build --manifest-path rust/Cargo.toml
cargo build --manifest-path rust/Cargo.toml
echo cargo build --manifest-path nobodywho/nobodywho/Cargo.toml
RUSTFLAGS=-Awarnings cargo build --manifest-path nobodywho/nobodywho/Cargo.toml
