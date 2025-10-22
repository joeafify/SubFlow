// SubFlowSubscription.cdc
// Smart contract for managing subscription plans and subscriptions on Flow blockchain

access(all) contract SubFlowSubscription {

    // View structs for returning data
    access(all) struct PlanView {
        access(all) let id: UInt64
        access(all) let price: UFix64
        access(all) let duration: UInt64
        access(all) let creator: Address

        init(id: UInt64, price: UFix64, duration: UInt64, creator: Address) {
            self.id = id
            self.price = price
            self.duration = duration
            self.creator = creator
        }
    }

    access(all) struct SubscriptionView {
        access(all) let id: UInt64
        access(all) let subscriber: Address
        access(all) let planId: UInt64
        access(all) let startTime: UFix64
        access(all) let isActive: Bool

        init(id: UInt64, subscriber: Address, planId: UInt64, startTime: UFix64, isActive: Bool) {
            self.id = id
            self.subscriber = subscriber
            self.planId = planId
            self.startTime = startTime
            self.isActive = isActive
        }
    }

    // Events
    access(all) event PlanCreated(planId: UInt64, creator: Address, price: UFix64, duration: UInt64)
    access(all) event Subscribed(subscriptionId: UInt64, subscriber: Address, planId: UInt64)
    access(all) event Cancelled(subscriptionId: UInt64, subscriber: Address)

    // Plan resource - represents a subscription plan
    access(all) resource Plan {
        access(all) let id: UInt64
        access(all) let price: UFix64
        access(all) let duration: UInt64  // in seconds
        access(all) let creator: Address

        init(id: UInt64, price: UFix64, duration: UInt64, creator: Address) {
            self.id = id
            self.price = price
            self.duration = duration
            self.creator = creator
        }
    }

    // Subscription resource - represents an active subscription
    access(all) resource Subscription {
        access(all) let id: UInt64
        access(all) let subscriber: Address
        access(all) let planId: UInt64
        access(all) let startTime: UFix64
        access(all) var isActive: Bool

        init(id: UInt64, subscriber: Address, planId: UInt64) {
            self.id = id
            self.subscriber = subscriber
            self.planId = planId
            self.startTime = getCurrentBlock().timestamp
            self.isActive = true
        }

        // Cancel the subscription
        access(all) fun cancel() {
            self.isActive = false
        }
    }

    // Storage
    access(self) var plans: @{UInt64: Plan}
    access(self) var subscriptions: @{UInt64: Subscription}
    access(self) var nextPlanId: UInt64
    access(self) var nextSubscriptionId: UInt64

    // Initialize contract storage
    init() {
        self.plans <- {}
        self.subscriptions <- {}
        self.nextPlanId = 1
        self.nextSubscriptionId = 1
    }

    // Public function to create a new plan
    // Only the creator can manage their plan
    access(all) fun createPlan(price: UFix64, duration: UInt64, creator: Address): UInt64 {
        let planId = self.nextPlanId
        self.nextPlanId = self.nextPlanId + 1

        let plan <- create Plan(id: planId, price: price, duration: duration, creator: creator)
        self.plans[planId] <-! plan

        emit PlanCreated(planId: planId, creator: creator, price: price, duration: duration)

        return planId
    }

    // Public function to subscribe to a plan
    access(all) fun subscribe(planId: UInt64, subscriber: Address): UInt64 {
        pre {
            self.plans[planId] != nil: "Plan does not exist"
        }

        let subscriptionId = self.nextSubscriptionId
        self.nextSubscriptionId = self.nextSubscriptionId + 1

        let subscription <- create Subscription(id: subscriptionId, subscriber: subscriber, planId: planId)
        self.subscriptions[subscriptionId] <-! subscription

        emit Subscribed(subscriptionId: subscriptionId, subscriber: subscriber, planId: planId)

        return subscriptionId
    }

    // Cancel a subscription - only subscriber can cancel their own subscription
    access(all) fun cancelSubscription(subscriptionId: UInt64, caller: Address) {
        pre {
            self.subscriptions[subscriptionId] != nil: "Subscription does not exist"
        }

        let subscription <- self.subscriptions.remove(key: subscriptionId)!
        let subscriber = subscription.subscriber

        // Only the subscriber can cancel their subscription
        assert(subscriber == caller, message: "Only subscriber can cancel their subscription")

        subscription.cancel()

        // Put it back (now cancelled)
        self.subscriptions[subscriptionId] <-! subscription

        emit Cancelled(subscriptionId: subscriptionId, subscriber: subscriber)
    }

    // Get plan details
    access(all) fun getPlan(planId: UInt64): {String: AnyStruct}? {
        if let planRef = &self.plans[planId] as &Plan? {
            return {
                "id": planRef.id,
                "price": planRef.price,
                "duration": planRef.duration,
                "creator": planRef.creator
            }
        }
        return nil
    }

    // Get subscription details
    access(all) fun getSubscription(subscriptionId: UInt64): {String: AnyStruct}? {
        if let subRef = &self.subscriptions[subscriptionId] as &Subscription? {
            return {
                "id": subRef.id,
                "subscriber": subRef.subscriber,
                "planId": subRef.planId,
                "startTime": subRef.startTime,
                "isActive": subRef.isActive
            }
        }
        return nil
    }

    // Get all plans
    access(all) fun getAllPlans(): {UInt64: {String: AnyStruct}} {
        let plans: {UInt64: {String: AnyStruct}} = {}
        for planId in self.plans.keys {
            if let plan = self.getPlan(planId: planId) {
                plans[planId] = plan
            }
        }
        return plans
    }

    // Get all subscriptions
    access(all) fun getAllSubscriptions(): {UInt64: {String: AnyStruct}} {
        let subscriptions: {UInt64: {String: AnyStruct}} = {}
        for subId in self.subscriptions.keys {
            if let sub = self.getSubscription(subscriptionId: subId) {
                subscriptions[subId] = sub
            }
        }
        return subscriptions
    }
}