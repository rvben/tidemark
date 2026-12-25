# The minimum supported Rust version, as a rustup toolchain name.
MSRV = $(shell sed -n 's/^rust-version = "\([0-9]*\.[0-9]*\)"$$/\1.0/p' Cargo.toml)

.PHONY: build test lint fmt fmt-check clippy score check msrv ci coverage ci-tools install release-patch release-minor release-major

build:
	cargo build --release

test:
	cargo nextest run
	cargo test --doc

fmt:
	cargo fmt

fmt-check:
	cargo fmt --check

clippy:
	cargo clippy --all-targets -- -D warnings

lint: fmt-check clippy

score: build
	clispec score ./target/release/tidemark

check: lint test

ci: check score

# Measure test coverage and write cobertura.xml for Codecov.
coverage:
	cargo tarpaulin --out xml

# Install the Rust toolchain and the pinned test runner on a bare runner.
ci-tools:
	rustup toolchain install
	cargo install cargo-nextest --version 0.9.143 --locked

install:
	cargo install --path .

release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major

# Check that the crate builds on the declared minimum supported Rust version.
msrv:
	cargo +$(MSRV) check --locked --all-targets
