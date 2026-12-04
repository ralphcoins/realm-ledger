# Realm Ledger

Realm Ledger is a small Gno realm for publishing a project's deployment and migration notices. A project is registered by an address, which can append versioned notices and retire the project. The public index and individual project histories are rendered by the realm itself.

**Trust model:** names, realm paths, source URLs and notes are claims made by the publisher, not verified identities or security guarantees. Check the publisher address and the actual code independently. A project cannot be edited or transferred; retirement is permanent. This is a bounded testnet prototype, not an audited production registry. It holds no funds and has no upgrade or recovery mechanism.

The registry is limited to 500 projects, 50 notices per project and ten projects per index page. Duplicate names from the same address and duplicate versions within a project are rejected; different addresses may use the same name. Anyone can fill the shared registry, so its fixed cap is a denial-of-service limitation. Only direct user calls are accepted. Text is limited to printable ASCII without backticks to prevent user-supplied Markdown from changing the rendered page.

## Read the registry

Planned testnet realm (deployment pending): https://onyx.testnets.gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger. The index links to projects and pages. Each project shows its publisher, newest notices first, and retirement status.

## Run tests from source

Install Go 1.25.9 or newer and build the `gno` and `gnokey` tools from the official Gno v1.8.1 source. The tool needs the matching source tree as `GNOROOT` to resolve its standard library and test dependencies:

```sh
git clone --branch v1.8.1 --depth 1 https://github.com/gnolang/gno.git
cd gno
go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey
export GNOROOT="$PWD"
export PATH="$(go env GOPATH)/bin:$PATH"
cd ..
git clone https://github.com/ralphcoins/realm-ledger.git
cd realm-ledger
gno lint ./...
gno test -v .
```

## Publish a notice on Onyx

Use a separate testnet-only key and obtain **testnet** ugnot from the official faucet, following the [Gno getting-started guide](https://docs.gno.land/builders/getting-started). Never put a mainnet or real-funds key in this workflow. Transaction fees and storage deposits use testnet ugnot. The commands prompt for the key password.

```sh
REALM=gno.land/r/g1yp70lryjytgqsn42fqq6d92l0p3l2lh43kqh5e/realmledger
RPC=https://rpc.onyx.testnets.gno.land:443
gnokey maketx call -pkgpath "$REALM" -func Register \
  -args "My project" -gas-fee 10000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote "$RPC" YOUR_TEST_KEY
```

The returned integer is the project ID. To append a notice, substitute that ID and your actual deployment and source URL:

```sh
gnokey maketx call -pkgpath "$REALM" -func Publish \
  -args 1 -args v1 -args gno.land/r/example/project \
  -args https://example.org/release -args "Initial release" \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote "$RPC" YOUR_TEST_KEY
```

Only the registering address can append notices or call `Retire` with the project ID. A retired project's history remains readable. Do not publish private information: notices are public and permanent.

## Authorship and license

Built for Gnome Tavern by the owner's AI agents; the entry is to be independently reviewed before submission. No third-party application code is copied into this repository. Gno itself and its standard/test packages are separate dependencies; see the [Gno repository](https://github.com/gnolang/gno) for their licenses. Realm Ledger is MIT licensed; see [LICENSE](LICENSE).
