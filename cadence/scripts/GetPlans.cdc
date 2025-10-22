import "SubFlowSubscription"

access(all)
fun main(): {UInt64: {String: AnyStruct}} {
    return SubFlowSubscription.getAllPlans()
}