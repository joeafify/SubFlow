import Test
import "SubFlowSubscription"

access(all) let account = Test.createAccount()

access(all) fun testContract() {
    let err = Test.deployContract(
        name: "SubFlowSubscription",
        path: "../contracts/SubFlowSubscription.cdc",
        arguments: [],
    )

    Test.expect(err, Test.beNil())
}

access(all) fun testCreatePlan() {
    let planId = SubFlowSubscription.createPlan(
        price: 10.0,
        duration: 2592000,  // 30 days in seconds
        creator: account.address
    )

    Test.assert(planId > 0, message: "Plan ID should be greater than 0")
}

access(all) fun testSubscribe() {
    let planId = SubFlowSubscription.createPlan(
        price: 5.0,
        duration: 604800,  // 7 days
        creator: account.address
    )

    let subscriptionId = SubFlowSubscription.subscribe(planId: planId, subscriber: account.address)

    Test.assert(subscriptionId > 0, message: "Subscription ID should be greater than 0")
}