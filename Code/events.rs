use alloy::sol;

sol! {
    // ── CCTP V2 events ──────────────────────────────────────────────────────────
    // Source: TokenMessengerV2 (0x28b5a0e9C621a5BadaA536219b3a228C8168cf5d on ETH)
    event DepositForBurn(
        address indexed burnToken,
        uint256 amount,
        address indexed depositor,
        bytes32 mintRecipient,
        uint32 destinationDomain,
        bytes32 destinationTokenMessenger,
        bytes32 destinationCaller,
        uint256 maxFee,
        uint32 indexed minFinalityThreshold,
        bytes hookData
    );

    // Source: MessageTransmitterV2 (0x81d40f21f12a8f0e3252bccb954d722d4c464b64 on ETH)
    event MessageSent(bytes message);

    // Destination: MessageTransmitterV2
    event MessageReceived(
        address indexed caller,
        uint32 sourceDomain,
        bytes32 indexed nonce,
        bytes32 sender,
        uint32 indexed finalityThresholdExecuted,
        bytes messageBody
    );

    // Destination: TokenMessengerV2
    event MintAndWithdraw(
        address indexed mintRecipient,
        uint256 amount,
        address indexed mintToken,
        uint256 feeCollected
    );
}

for receipt_log in receipt.inner.logs() {
    // 1. Source: DepositForBurn
    if let Ok(decoded) = receipt_log.log_decode::<DepositForBurn>() {
        ... // handle DepositForBurn event
    }
    // 2. Source: MessageSent
    else if let Ok(decoded) = receipt_log.log_decode::<MessageSent>() {
        ... // handle MessageSent event
    }
    ...
}