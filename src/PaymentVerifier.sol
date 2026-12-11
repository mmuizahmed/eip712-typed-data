// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PaymentVerifier {
    struct Payment {
        address recipient;
        uint256 amount;
    }

    bytes32 public constant DOMAIN_TYPEHASH = keccak256(
        "EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"
    );
    bytes32 public constant PAYMENT_TYPEHASH =
        keccak256("Payment(address recipient,uint256 amount)");
    bytes32 public domainSeparator;

    constructor() {
        domainSeparator = keccak256(
            abi.encode(
                DOMAIN_TYPEHASH,
                keccak256(bytes("PaymentVerifier")),
                keccak256(bytes("1")),
                block.chainid,
                address(this)
            )
        );
    }

    function hashPayment(Payment memory payment) public pure returns (bytes32) {
        return keccak256(abi.encode(PAYMENT_TYPEHASH, payment.recipient, payment.amount));
    }

    function getDigest(Payment memory payment) public view returns (bytes32) {
        return keccak256(abi.encodePacked("\x19\x01", domainSeparator, hashPayment(payment)));
    }

    function recoverSigner(Payment memory payment, bytes memory signature)
        public
        view
        returns (address)
    {
        require(signature.length == 65, "bad signature length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(signature, 32))
            s := mload(add(signature, 64))
            v := byte(0, mload(add(signature, 96)))
        }
        return ecrecover(getDigest(payment), v, r, s);
    }

    function verify(Payment memory payment, bytes memory signature, address signer)
        public
        view
        returns (bool)
    {
        return recoverSigner(payment, signature) == signer;
    }
}
