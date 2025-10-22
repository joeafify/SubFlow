import "SubFlowSubscription"

transaction(subscriptionId: UInt64, caller: Address) {
    prepare(account: &Account) {}

    execute {
        SubFlowSubscription.cancelSubscription(subscriptionId: subscriptionId, caller: caller)
        log("Cancelled subscription with ID: ".concat(subscriptionId.toString()))
    }
}