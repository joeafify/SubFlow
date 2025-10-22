import "SubFlowSubscription"

access(all)
fun main(subscriptionId: UInt64): {String: AnyStruct}? {
    return SubFlowSubscription.getSubscription(subscriptionId: subscriptionId)
}