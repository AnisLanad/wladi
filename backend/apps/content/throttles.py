from apps.accounts.throttles import IpScopedThrottle


class ContactThrottle(IpScopedThrottle):
    scope = "support_contact"
