# 2.2 Sandbox Account: IAM Identity Center and Bedrock Model Access

A dedicated sandbox account keeps course experiments away from anything that matters. This lecture sets one up step by step, signs you in without access keys on your laptop, and explains how Amazon Bedrock model access works today. The click-by-click setup guide is in this lecture's resources.

## What you'll learn

- Enable IAM Identity Center and create the sandbox account in AWS Organizations
- Add a user and assign the AdministratorAccess permission set
- Sign in with aws configure sso and aws sso login, or with aws login on a simple account
- How Amazon Bedrock model access works: enabled on first use, plus the Anthropic first-time use form
- Why only a deny on bedrock:InvokeModel blocks a model

**Exam focus:** AIP-C01 tasks 2.3 and 3.2  
**Hands-on:** Lab L01 builds the course's cost guards in this account with Terraform.

## Files

- [`sandbox-setup-guide.md`](./sandbox-setup-guide.md)

## Official documentation

- [What is IAM Identity Center? - AWS IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/what-is.html)
- [Enable IAM Identity Center - AWS IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/enable-identity-center.html)
- [Configure user access with the default IAM Identity Center directory](https://docs.aws.amazon.com/singlesignon/latest/userguide/quick-start-default-idc.html)
- [Customizing the AWS access portal URL - AWS IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/howtochangeURL.html)
- [Creating a member account in an organization with AWS Organizations](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_accounts_create.html)
- [Configuring IAM Identity Center authentication with the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html)
- [Login for AWS local development using console credentials](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sign-in.html)
- [Security best practices in IAM - AWS Identity and Access Management](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [Service control policies (SCPs) - AWS Organizations](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)
- [Request access to models - Amazon Bedrock](https://docs.aws.amazon.com/bedrock/latest/userguide/model-access.html)
- [Supported AWS services for Sign up for AWS (new) - AWS Account Management](https://docs.aws.amazon.com/accounts/latest/reference/supported-services-sign-up-new.html)

---
[Back to the course index](../README.md)
