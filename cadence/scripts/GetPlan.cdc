import "SubFlowSubscription"

access(all)
fun main(planId: UInt64): {String: AnyStruct}? {
    return SubFlowSubscription.getPlan(planId: planId)
}