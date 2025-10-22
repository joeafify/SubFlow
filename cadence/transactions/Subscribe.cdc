import "SubFlowSubscription"

transaction(planId: UInt64, subscriber: Address) {
    prepare(account: &Account) {}

    execute {
        let subscriptionId = SubFlowSubscription.subscribe(planId: planId, subscriber: subscriber)
        log("Created subscription with ID: ".concat(subscriptionId.toString()))
    }
}