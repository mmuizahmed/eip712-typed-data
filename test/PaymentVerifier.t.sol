// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/PaymentVerifier.sol";

contract PaymentVerifierTest is Test {
    PaymentVerifier verifier;
    uint256 signerKey = 0xA11CE;
    address signer;
    address recipient = makeAddr("recipient");

    function setUp() public {
        verifier = new PaymentVerifier();
        signer = vm.addr(signerKey);
    }

    function signPayment(PaymentVerifier.Payment memory payment)
        internal
        view
        returns (bytes memory)
    {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, verifier.getDigest(payment));
        return abi.encodePacked(r, s, v);
    }

    function testValidSignatureVerifies() public view {
        PaymentVerifier.Payment memory payment =
            PaymentVerifier.Payment({recipient: recipient, amount: 1 ether});
        assertTrue(verifier.verify(payment, signPayment(payment), signer));
    }

    function testWrongAmountFails() public view {
        PaymentVerifier.Payment memory payment =
            PaymentVerifier.Payment({recipient: recipient, amount: 1 ether});
        bytes memory signature = signPayment(payment);
        payment.amount = 2 ether;
        assertFalse(verifier.verify(payment, signature, signer));
    }

    function testWrongRecipientFails() public {
        PaymentVerifier.Payment memory payment =
            PaymentVerifier.Payment({recipient: recipient, amount: 1 ether});
        bytes memory signature = signPayment(payment);
        payment.recipient = makeAddr("attacker");
        assertFalse(verifier.verify(payment, signature, signer));
    }
}
