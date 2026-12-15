use std::path::{Path, PathBuf};

/// Deployed mainnet program data, including its zero padding.
pub const MAINNET_CORE_V0_DUMP_SHA256_HEX: &str =
    "a9ce97f30d37f905ee55c7e72d3777c9fc6c5108a501d9e790526a9ffb3a5af1";
/// `solana/Dockerfile` build of 2e014e694 for the mainnet program ID; equals the mainnet dump without padding.
pub const SOURCE_BUILT_CORE_V0_SHA256_HEX: &str =
    "15df5e031a12148dc1405bdeaaf455bfe1ba7193757d80e00f3a2b8c32c067d5";
pub const CANDIDATE_CORE_ELF_PATH_VARIABLE: &str = "WORMHOLE_CORE_CANDIDATE_ELF";
pub const CANDIDATE_CORE_SHA256_VARIABLE: &str = "WORMHOLE_CORE_CANDIDATE_SHA256";

fn fixture_path(file_name: &str) -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("fixtures")
        .join(file_name)
}

fn hex_encoded_sha256(elf_bytes: &[u8]) -> String {
    solana_sha256_hasher::hash(elf_bytes)
        .to_bytes()
        .iter()
        .map(|byte| format!("{byte:02x}"))
        .collect()
}

fn read_elf_with_pinned_sha256(elf_path: &Path, pinned_sha256_hex: &str) -> Vec<u8> {
    let elf_bytes = std::fs::read(elf_path)
        .unwrap_or_else(|read_error| panic!("cannot read {} ({read_error})", elf_path.display()));
    assert_eq!(
        hex_encoded_sha256(&elf_bytes),
        pinned_sha256_hex,
        "{} is not the pinned binary",
        elf_path.display()
    );
    elf_bytes
}

/// The deployed mainnet core. Dump it with
/// `solana program dump worm2ZoG2kUd4vFXhvjh93UUH596ayRfgQ2MgjNMTth fixtures/core-mainnet-v0.so --url mainnet-beta`.
pub fn read_mainnet_core_v0_elf() -> Vec<u8> {
    read_elf_with_pinned_sha256(
        &fixture_path("core-mainnet-v0.so"),
        MAINNET_CORE_V0_DUMP_SHA256_HEX,
    )
}

fn elf64_file_length_bytes(elf_bytes: &[u8]) -> usize {
    let section_header_offset =
        u64::from_le_bytes(elf_bytes[0x28..0x30].try_into().expect("8 bytes"));
    let section_header_entry_size =
        u16::from_le_bytes(elf_bytes[0x3a..0x3c].try_into().expect("2 bytes"));
    let section_header_count =
        u16::from_le_bytes(elf_bytes[0x3c..0x3e].try_into().expect("2 bytes"));
    usize::try_from(section_header_offset).expect("offset fits in usize")
        + usize::from(section_header_entry_size) * usize::from(section_header_count)
}

pub fn is_sbpf_v3_elf(elf_bytes: &[u8]) -> bool {
    const ELF64_FLAGS_OFFSET: usize = 0x30;
    const SBPF_V3_FLAGS: u32 = 3;
    u32::from_le_bytes(
        elf_bytes[ELF64_FLAGS_OFFSET..ELF64_FLAGS_OFFSET + 4]
            .try_into()
            .expect("4 bytes"),
    ) == SBPF_V3_FLAGS
}

fn mainnet_core_v0_elf_without_padding() -> Vec<u8> {
    let mut elf_bytes = read_mainnet_core_v0_elf();
    let elf_length_bytes = elf64_file_length_bytes(&elf_bytes);
    assert!(
        elf_bytes[elf_length_bytes..].iter().all(|byte| *byte == 0),
        "mainnet dump has nonzero bytes after the ELF"
    );
    elf_bytes.truncate(elf_length_bytes);
    elf_bytes
}

pub fn read_candidate_core_elf() -> Vec<u8> {
    match std::env::var_os(CANDIDATE_CORE_ELF_PATH_VARIABLE) {
        Some(candidate_elf_path) => {
            let candidate_elf_path = Path::new(&candidate_elf_path);
            match std::env::var(CANDIDATE_CORE_SHA256_VARIABLE) {
                Ok(pinned_sha256_hex) => {
                    read_elf_with_pinned_sha256(candidate_elf_path, &pinned_sha256_hex)
                }
                Err(std::env::VarError::NotUnicode(_)) => {
                    panic!("{CANDIDATE_CORE_SHA256_VARIABLE} is not UTF-8")
                }
                Err(std::env::VarError::NotPresent) => std::fs::read(candidate_elf_path)
                    .unwrap_or_else(|read_error| {
                        panic!(
                            "cannot read {} ({read_error})",
                            candidate_elf_path.display()
                        )
                    }),
            }
        }
        None => {
            let source_built_elf = mainnet_core_v0_elf_without_padding();
            assert_eq!(
                hex_encoded_sha256(&source_built_elf),
                SOURCE_BUILT_CORE_V0_SHA256_HEX
            );
            source_built_elf
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mainnet_dump_without_padding_is_the_source_build() {
        assert_eq!(
            hex_encoded_sha256(&mainnet_core_v0_elf_without_padding()),
            SOURCE_BUILT_CORE_V0_SHA256_HEX
        );
    }
}
