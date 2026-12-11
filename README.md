# EIP-712 Typed Data

Sign a `Payment` struct (recipient + amount) as typed data.
Domain separator ties the signature to this contract and chain.
Changing amount or recipient makes verification fail.

Run tests:
```bash
forge test
```
