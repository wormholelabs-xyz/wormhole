# requireCanonicalFactory under Canton 3 package upgrades

## Result

The pin is weaker than "the CoinFactory version that the guardians vetted". An outside attacker cannot break it.

`requireCanonicalFactory` (`Manager.daml:146-154`) accepts a contract with these properties:

- Its package name is `token-cip0056`. Any author and any version are accepted.
- Its template is `Token.CIP0056.CoinFactory:CoinFactory`.
- Its `admin` field is gg.

The check runs only at registration and at a factory change. On each later burn or mint, the submitter selects the code that runs with gg authority. It can be any `token-cip0056` version that each gg host has vetted at that time. No check ties it to the package id of the vendored `token-cip0056-0.2.0.dar`.

`canton/REDTEAM.md:50-53` and `canton/README.md:1063-1071` already state this correctly.

## What the check compares

- Contract id: no. The caller supplies it.
- Package id: no. The engine checks the template name and the package name only.
- `admin`: yes. `coinFactoryView` is the template record, not the interface view. `admin` is the only signatory. Thus a match shows that gg authorized the create.

`fetchFromInterface` is an interface `fetch` followed by `fromInterface @t` (daml-stdlib 3.7.3, `DA/Internal/Interface.daml:160-165`).

## Engine behavior

- The interface fetch is dynamic. The engine resolves the package name through the package preference of the transaction. It converts the contract to the target type and computes the signatories and the ensure clause again (canton `SBuiltinFun.scala:1707-1775`).
- `fromInterface @CoinFactory` is static. The result is `Some` for the same package id. It converts the contract for the same qualified name and package name. Otherwise it gives `None` (`SBuiltinFun.scala:1929-1960`).
- A failed conversion is a hard error, not `None` (`SBuiltinFun.scala:3410-3433`). This can cause a denial of service. It cannot cause a bypass.
- An interface exercise takes its template id from the interface fetch (`SBuiltinFun.scala:1839-1860`). Thus `BurnMintFactory_BurnMint` (`Manager.daml:1052`, `Deposit.daml:37`) runs the `CoinFactory` code of the preferred package, with gg and user authority.
- The submitter sets the preference (`package_id_selection_preference`). Confirmers run the transaction again with the package ids of the submitter (`ModelConformanceChecker.scala:317-343`).
- Each active participant that hosts a party of the transaction must vet each package that the transaction uses. If not, the transaction fails with `UnvettedPackages` (`ModelConformanceChecker.scala:409, 465-481`).

Version note: this analysis reads canton `main`. A disassembly of the 3.7.3 jar confirms `fromInterface` only. The other paths in 3.7.3 are not confirmed.

## Scenarios

| Scenario | Result |
|---|---|
| Attacker vets a new `token-cip0056` version on its own participant only | Rejected. The gg hosts did not vet it. |
| The new version is vetted on each gg host (social engineering, careless upload; upload vets by default) | The attacker code runs with gg mint authority. A name squatter can publish a package with the name `token-cip0056`. |
| An old version stays vetted after an upgrade | The submitter can select the old code. The trust is the weakest vetted version. |
| A gg host vets a version later | Registered deployments trust that version too, because the code is selected again for each transaction. |
| One gg host unvets a version | It blocks those transactions. One host cannot add a version alone. |

## Recommendations

1. Operations (necessary in all cases):
   - Make `token-cip0056` vetting on gg hosts a governed decision. Vet exactly one reviewed package id on each host.
   - Unvet the old package id after each upgrade.
   - Do not upload a DAR that contains a package with the name `token-cip0056` to a gg host without review.
   - Monitor the vetted packages of the gg hosts for package ids with that name.
2. On-chain (optional): pin the exact package id before the gg-authority burn and mint calls. Fetch the factory by interface. Then check `interfaceTypeRep iface == templateTypeRep @CoinFactory` before `BurnMintFactory_BurnMint`. `interfaceTypeRep` gives the full template id with the package id (`SBuiltinFun.scala:2727-2734`).
   - Not confirmed: that `TemplateTypeRep` equality compares package ids. Prove it with a two-version test first.
   - Cost: each `token-cip0056` upgrade then needs a new `ntt` package. The current test harness cannot build two versions (`REDTEAM.md:47-48`).
3. Wording: rename `coinFactoryView`, because it is the template record. Add "by package name" to the comment at `Manager.daml:144`.
