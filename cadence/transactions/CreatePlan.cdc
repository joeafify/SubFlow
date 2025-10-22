import "SubFlowSubscription"

transaction(price: UFix64, duration: UInt64, creator: Address) {
    prepare(account: &Account) {}

    execute {
        let planId = SubFlowSubscription.createPlan(price: price, duration: duration, creator: creator)
        log("Created plan with ID: ".concat(planId.toString()))
    }
}