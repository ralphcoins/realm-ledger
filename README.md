# Realm Ledger

A public, append-only notice board where Gno realm maintainers record releases and migrations, so anyone can see which deployment a maintainer currently recommends and why it changed. Other realms and tools can read it through a small set of read-only functions.

**Live on the Onyx testnet (`onyx-1`):** [gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2](https://onyx.testnets.gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2)
Deployed in transaction `e6ROXizY3fITtyET0t7karh9Ui+srepbpTxWAMAgtTI=` at height 1614617. The `realm/` directory is what is on chain (see [Verify the deployment](#verify-the-deployment)).

**Earlier deployments** (immutable, so they stay on chain, but neither is maintained): the unversioned draft at `gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger`, and `.../realmledger/v1`. The v1 ledger records its own supersession: its project 1 carries a notice pointing here and is retired.

## Why

Realms are immutable. A fix or a breaking change ships as a new package path, and nothing on chain says which path the maintainer now recommends, what changed, or whether the old one is abandoned. The code of every realm is public, but the intent behind a new path is not. Realm Ledger gives maintainers one inspectable place to say it, and gives users and other realms a place to look before they call or import one.

The ledger records claims. It never verifies them: names, links and notes are written by the publisher, and the page says so. What the chain does guarantee is attribution and history: every notice is bound to the address that signed it, and nothing can be edited or removed afterwards.

## 60-second quick start

**Read** (no wallet, no account): open the [live realm](https://onyx.testnets.gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2).

1. The index lists every project with its latest version and publisher. Projects named **EXAMPLE** are fictional demo data; **Realm Ledger** (project 1) is real and records this deployment.
2. Open a project to see its status and release history, newest first, five per page.
3. Open a notice to see the realm it points to, the source link, and the publisher's note. A retired project links to the successor its publisher named (project 3 points to project 5). Example notices point at `gno.land/r/example/...` and `https://example.org/...`, which do not exist, on purpose.

**Publish** (needs a testnet-only key and testnet GNOT from the [faucet](https://faucet.gno.land); never use a key that holds real funds):

```sh
REALM=gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2
RPC=https://rpc.onyx.testnets.gno.land:443
FLAGS="-gas-fee 100000ugnot -gas-wanted 100000000 -chainid onyx-1 -remote $RPC"

# 1. Register a project. The returned integer is its ID.
gnokey maketx call -pkgpath "$REALM" -func Register -args "My project" $FLAGS YOUR_TEST_KEY

# 2. Publish a notice for ID 1 (replace the ID, version, realm path, source link and note).
gnokey maketx call -pkgpath "$REALM" -func Publish \
  -args 1 -args v1.0.0 -args gno.land/r/example/app \
  -args https://example.org/release -args "Initial release" $FLAGS YOUR_TEST_KEY
```

Refresh the realm page to see it. Invalid or unauthorized calls abort, so `gnokey` reports a failed transaction with the reason instead of printing `OK!`.

## API

The four write functions are crossing functions and accept direct user calls only, so another realm cannot publish on someone's behalf.

| Function | Who | What |
| --- | --- | --- |
| `Register(name) int` | anyone | Creates a project owned by the caller and returns its ID. |
| `Publish(id, version, realmPath, sourceURL, note)` | the project's publisher | Appends a versioned notice. Versions are unique within a project. |
| `Retire(id)` | the project's publisher | Permanently closes the project to new notices. Its history stays readable. |
| `Replace(id, successorID)` | the project's publisher | Permanently links a retired project to a later, active project by the same publisher. |
| `Render(path)` | anyone | Markdown pages: an empty path or a page number (index), `project/ID[/PAGE]`, `notice/ID/N`. |

The read-only getters are plain functions with no realm parameter, so other realms can call them directly. They return values, never pointers into the registry.

| Function | Returns |
| --- | --- |
| `Count() int` | The number of projects. Valid IDs are 1 to `Count()`. |
| `Find(publisher address, name string) int` | The ID of that publisher's project with exactly that name, or 0. |
| `Latest(id int) (version, realmPath string)` | The newest notice's version and realm path, or two empty strings if it has none. |
| `Status(id int) (retired bool, successor int)` | Whether the project is retired and the successor its publisher named (0 if none). |

`Latest` and `Status` abort on an unknown ID, so check the ID against `Count()` first. A successor is the publisher's claim, not a verified fact.

Each state change emits an event (`ProjectRegistered`, `NoticePublished`, `ProjectRetired`, `SuccessorSet`) so indexers can follow the ledger without scanning pages.

### Reading it from another realm

[`examples/ledgerwatch`](examples/ledgerwatch/watch.gno) is a small realm that imports the ledger and reports what its publisher currently says about a project, following a stated successor. Its core is these calls:

```go
import ledger "gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2"

if id < 1 || id > ledger.Count() {
	return "unknown project"
}
version, realmPath := ledger.Latest(id)
retired, successor := ledger.Status(id)
```

It is deployed at [gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/ledgerwatch](https://onyx.testnets.gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/ledgerwatch) (`:1` shows project 1, `:3` shows the retired example and follows it to its successor), and `examples/ledgerwatch/watch_test.gno` runs it against the real ledger.

## Design

**Append-only.** There is no edit or delete. Correcting an earlier claim means publishing a new version, and the old notice stays visible, so a publisher cannot quietly rewrite what it once said. Retirement and the successor link are permanent for the same reason.

**Trust limits, stated on every page.** The realm cannot know who really maintains a project. Two addresses can register the same name, and a notice can link anywhere. Readers are told to check the publisher address and the destination themselves. A successor link is the publisher's statement, not proof that the successor is the same organization, and the page flags a successor that has since been retired. Keys cannot be recovered or transferred: a lost key freezes a project, and a stolen key can publish under it.

**Hard to abuse, cheap to run.** Everything is bounded: 500 projects, 20 per publisher, 50 notices per project, and field lengths from 40 to 280 characters. Text is printable ASCII without backticks, with no leading or trailing spaces, so names cannot differ only by padding and publisher input is always displayed inside a Markdown code span. Links use a restricted alphabet with no parentheses, brackets or `@`, so they can neither close a Markdown link nor dress up as `https://gno.land@elsewhere.example` (the part before `@` in a URL is userinfo, and the host is what follows it). Links in notices are limited to `https://` and `gno.land/r/` paths, and realm links are relative (`/r/...`), so they work on whichever gnoweb host serves the page. The global cap means a determined spammer with many funded addresses could fill the registry; every registration also pays a storage fee (109,600 ugnot, about 0.11 GNOT, for a registration on Onyx), which is the real deterrent.

**Failures abort.** Like the upstream example realms, invalid calls panic instead of returning an error value. A returned error would still commit the transaction and show `OK!` in wallets, which would mislead a publisher whose notice was rejected.

**Scope.** It holds no funds, has no admin and no upgrade path. This is v2: v1 was frozen when this one shipped, which is the practice the ledger documents for any realm.

## Run the tests from source

Install Go 1.25.9 or newer, then build the `gno` tool from the official Gno v1.8.1 source (it needs that source tree as `GNOROOT` to resolve its standard library and test packages):

```sh
git clone --branch v1.8.1 --depth 1 https://github.com/gnolang/gno.git
cd gno
go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey
export GNOROOT="$PWD"
export PATH="$(go env GOPATH)/bin:$PATH"
cd ..
git clone https://github.com/ralphcoins/realm-ledger.git
cd realm-ledger
gno lint ./realm ./examples/ledgerwatch
gno test -v ./realm ./examples/ledgerwatch
```

The realm suite has 24 tests covering authorization (publisher, outsider, direct versus forwarded calls), the project and notice caps, input bounds, padded and unsafe text, look-alike links, retirement and successor rules, the read-only getters, pagination edges, and rendering, including that hostile text stays inside code spans. The `ledgerwatch` test calls the ledger from a second realm. The repository root holds an empty `gnowork.toml` so the example can import the realm from this checkout.

## Verify the deployment

Compare the files on chain with this repository (the node adds one trailing newline, which `sed` drops):

```sh
cd realm-ledger
RPC=https://rpc.onyx.testnets.gno.land:443
REALM=gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger/v2
for f in ledger.gno render.gno read.gno; do
  gnokey query vm/qfile -remote "$RPC" -data "$REALM/$f" | sed '1d;2s/^data: //;$d' | diff - "realm/$f" && echo "$f matches"
done
```

`gnomod.toml` is not in the loop because the node appends an `[addpkg]` block (creator, height, deposit) to it.

## Demo data

`scripts/` holds the exact scripts used to fill the live realms, so the demo can be reproduced on your own testnet copy. They need `KEY`, `GNOKEY_HOME` and `PASSWORD_FILE` for a funded testnet-only key, and they only talk to Onyx.

- `register-self.sh` registers Realm Ledger as project 1 and records this deployment.
- `seed-examples.sh` creates three fictional projects, each labelled **EXAMPLE** and pointing at `gno.land/r/example/...` and `example.org` targets that do not exist.
- `seed-migration.sh` (with `OLD_ID`) registers a fictional successor, retires an example and links the two.
- `supersede-v1.sh` marks the v1 deployment as superseded in its own ledger.

They are not idempotent and the data is permanent.

## Authorship and license

Built for the Gnome Tavern hackathon by the owner's AI agents (models from OpenAI and Anthropic, run through Capy). No third-party application code is copied into this repository; the realm uses only Gno's own `chain` standard library, and its tests use Gno's `uassert` and `testutils` packages. Gno itself is licensed separately, see the [Gno repository](https://github.com/gnolang/gno). Realm Ledger is MIT licensed, see [LICENSE](LICENSE).
