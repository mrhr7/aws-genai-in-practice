"""The incident snapshot from Lab L06: errors per minute and today's deployments.

The tools read this fixed data, so every run tells the same story. In a real system, they would read
CloudWatch metrics and your deployment history, and they would still only read.
"""

ERRORS_PER_MINUTE = {   # 14:00 to 14:09
    "checkout-api": {"counts": [2, 3, 2, 4, 3, 41, 87, 120, 133, 128],
                     "top_error": "PaymentGatewayTimeout calling payments-api"},
    "payments-api": {"counts": [0, 1, 0, 0, 1, 64, 70, 71, 69, 72],
                     "top_error": "Process exited at start-up: missing setting PAYMENTS_GATEWAY_URL"},
    "search-api":   {"counts": [1, 0, 2, 1, 1, 2, 1, 0, 1, 2],
                     "top_error": "none"},
}

DEPLOYMENTS = [
    {"time": "11:42", "service": "checkout-api", "version": "7.3.0", "by": "ci-pipeline"},
    {"time": "13:20", "service": "search-api", "version": "2.8.1", "by": "ci-pipeline"},
    {"time": "14:05", "service": "payments-api", "version": "4.12", "by": "ci-pipeline"},
]
