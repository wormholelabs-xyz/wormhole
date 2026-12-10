package db

import (
	"errors"
	"fmt"

	"github.com/dgraph-io/badger/v3"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

// VAA v2 (whitepaper 0018) are stored separately from VAA v1, under signed_v2/{chain}/{emitter}/{sequence}. A message's
// VAA v2 is only stored once it has a post-quantum signature block: until then, its VAA v1 is equivalent to its VAA v2
// with only a secp256k1 block.

// V2Bytes returns the database key of a VAA v2.
func (i *VAAID) V2Bytes() []byte {
	return []byte(fmt.Sprintf("signed_v2/%d/%s/%d", i.EmitterChain, i.EmitterAddress, i.Sequence))
}

// StoreSignedVAAv2Batch writes VAA v2s to the database, replacing any stored VAA v2 of the same messages. Callers merge
// signature blocks before storing.
func (d *Database) StoreSignedVAAv2Batch(vaaBatch []*vaa.VAA) error {
	batchTx := d.db.NewWriteBatch()
	defer batchTx.Cancel()

	for _, v := range vaaBatch {
		if v.Version != vaa.VAAVersion2 || len(v.SignatureBlocks) == 0 {
			panic("StoreSignedVAAv2Batch called for a VAA that is not a signed VAA v2")
		}
		b, err := v.Marshal()
		if err != nil {
			return fmt.Errorf("failed to marshal VAA v2: %w", err)
		}
		if err := batchTx.Set(VaaIDFromVAA(v).V2Bytes(), b); err != nil {
			return err
		}
	}

	err := batchTx.Flush()
	storedVaaTotal.Add(float64(len(vaaBatch)))
	return err
}

// GetSignedVAAv2Bytes returns the stored VAA v2 of a message, or ErrVAANotFound.
func (d *Database) GetSignedVAAv2Bytes(id VAAID) (b []byte, err error) {
	if err := d.db.View(func(txn *badger.Txn) error {
		item, err := txn.Get(id.V2Bytes())
		if err != nil {
			return err
		}
		b, err = item.ValueCopy(nil)
		return err
	}); err != nil {
		if errors.Is(err, badger.ErrKeyNotFound) {
			return nil, ErrVAANotFound
		}
		return nil, err
	}
	return b, nil
}
