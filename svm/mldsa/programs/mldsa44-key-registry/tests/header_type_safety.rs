//! `PreparedKeyHeader` must be built only through its checked constructors.
// The explicit `&` selects the probe impl; removing it changes method resolution.
#![allow(clippy::needless_borrow)]

use std::marker::PhantomData;

use wormhole_mldsa44_key_registry::state::PreparedKeyHeader;

/// Autoref method resolution: the impl on `TraitProbe<T>` wins when `T` has the trait.
struct TraitProbe<T>(PhantomData<T>);

trait ImplementsAnyBitPattern {
    fn implements_any_bit_pattern(&self) -> bool {
        true
    }
}
impl<T: bytemuck::AnyBitPattern> ImplementsAnyBitPattern for TraitProbe<T> {}

trait LacksAnyBitPattern {
    fn implements_any_bit_pattern(&self) -> bool {
        false
    }
}
impl<T> LacksAnyBitPattern for &TraitProbe<T> {}

trait ImplementsZeroable {
    fn implements_zeroable(&self) -> bool {
        true
    }
}
impl<T: bytemuck::Zeroable> ImplementsZeroable for TraitProbe<T> {}

trait LacksZeroable {
    fn implements_zeroable(&self) -> bool {
        false
    }
}
impl<T> LacksZeroable for &TraitProbe<T> {}

#[test]
fn trait_probe_detects_bytemuck_traits() {
    assert!((&TraitProbe::<[u8; 48]>(PhantomData)).implements_any_bit_pattern());
    assert!((&TraitProbe::<[u8; 48]>(PhantomData)).implements_zeroable());
    assert!(!(&TraitProbe::<String>(PhantomData)).implements_any_bit_pattern());
    assert!(!(&TraitProbe::<String>(PhantomData)).implements_zeroable());
}

/// Without these traits, `bytemuck::from_bytes`, `cast`, `checked::*` and `zeroed` do not compile.
#[test]
fn prepared_key_header_cannot_be_cast_from_bytes_or_zeroed() {
    assert!(!(&TraitProbe::<PreparedKeyHeader>(PhantomData)).implements_any_bit_pattern());
    assert!(!(&TraitProbe::<PreparedKeyHeader>(PhantomData)).implements_zeroable());
}
