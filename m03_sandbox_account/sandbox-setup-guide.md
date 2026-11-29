# Set up your AWS sandbox and CLI sign-in

This is the click-by-click guide for lecture 3, "Your AWS sandbox account". Every lab after it assumes the
following:

- an AWS account that you use only for this course;
- an AWS CLI profile named **`aip-sandbox`** that signs in with short-term credentials, with no access keys on your laptop;
- the region **us-east-1**.

First, choose your path. Lecture 2, "Mistakes that stay cheap", compares the two kinds of account.

| | Path A: advanced account (all labs) | Path B: simple account (most labs) |
|---|---|---|
| Hard spend limit | No (budgets and alarms only) | Yes, from $20/month |
| CLI sign-in | IAM Identity Center (`aws sso login`) | Console credentials (`aws login`) |
| Time to set up | about 30 minutes | about 10 minutes |

You need **AWS CLI v2.32.0 or later**. Check with `aws --version`.

---

## Path A: IAM Identity Center with a sandbox account

A new AWS account has no single sign-on and no start URL. You create them in the following steps.

> **Free plan accounts:** creating an organization (step 1) automatically upgrades your account to a paid
> plan with pay-as-you-go pricing, and your free tier credits expire immediately.
> ([AWS docs](https://docs.aws.amazon.com/singlesignon/latest/userguide/enable-identity-center.html))

### 1. Enable IAM Identity Center (this creates the organization)

1. Sign in to the AWS Management Console of your main account, as an administrator. For a brand new account,
   that is the root user.
2. Open the [IAM Identity Center console](https://console.aws.amazon.com/singlesignon) and pick the region
   you want Identity Center to live in. us-east-1 is fine. **Note this region.** It is your *SSO region*, and
   changing it later means deleting and recreating the instance.
3. Choose **Enable**. If your account isn't in an organization yet, you see **Enable IAM Identity Center with
   AWS Organizations**. Choose **Enable** again. Your account becomes the **management account** of a new
   organization.

This creates an *organization instance*, which is the only kind that can give access to AWS accounts. Don't
choose an *account instance*: it can only be used for applications.

Docs: [Enable IAM Identity Center](https://docs.aws.amazon.com/singlesignon/latest/userguide/enable-identity-center.html)

### 2. Create the sandbox account

1. Open the [AWS Organizations console](https://console.aws.amazon.com/organizations/v2), go to **AWS accounts**,
   and choose **Add an AWS account**, then **Create an AWS account**.
2. **AWS account name:** `aip-sandbox`.
3. **Email address of the account's owner:** an address that no other AWS account uses. Many mail providers
   accept plus addressing, for example `you+aip-sandbox@example.com`.
4. Leave the IAM role name as `OrganizationAccountAccessRole` and choose **Create AWS account**. It takes a few
   minutes. If AWS says the organization is still initializing, wait an hour and try again.

Docs: [Create a member account](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_accounts_create.html)

### 3. Add yourself as an Identity Center user

1. In IAM Identity Center, choose **Users**, then **Add user**.
2. Choose a username you'll remember, because it can't be changed later. Pick **Send an email to this user
   with password setup instructions**, and enter your email, first name and last name.
3. Create a group, for example `Admin team`, add the user to it, and choose **Add user**.
4. Open the email **Invitation to join IAM Identity Center**, which comes from `no-reply@signin.aws` or
   `no-reply@login.awsapps.com`. Choose **Accept invitation**, set a password, and register an MFA device.

Docs: [Configure user access with the default directory](https://docs.aws.amazon.com/singlesignon/latest/userguide/quick-start-default-idc.html)

### 4. Give your user access to the sandbox account

1. In IAM Identity Center, under **Multi-account permissions**, choose **AWS accounts**.
2. Select the **aip-sandbox** account (not the management account), then **Assign users or groups**.
3. Select your group, choose **Next**, then **Create permission set**: **Predefined permission set**, then
   **AdministratorAccess**, keeping the defaults. Refresh, select it, choose **Next**, then **Submit**.

The labs create IAM roles for Lambda and Bedrock, and **PowerUserAccess can't create IAM roles**. That's why
the sandbox gets AdministratorAccess. Use it only in this sandbox account: the separate account and its budget
alarms (lab L01) fence it in.

### 5. Find your start URL

In IAM Identity Center, open the **Dashboard**. Under **Settings summary**, the **AWS access portal URL** is
your start URL. It looks like `https://d-xxxxxxxxxx.awsapps.com/start`. The invitation email contains it too.

You can choose **Customize** to get `https://your-name.awsapps.com/start`, but only once: it can't be changed
again. ([docs](https://docs.aws.amazon.com/singlesignon/latest/userguide/howtochangeURL.html))

### 6. Create the CLI profile

```
aws configure sso --profile aip-sandbox
```

| Prompt | Answer |
|---|---|
| SSO session name (Recommended) | `aip` (any name) |
| SSO start URL | your AWS access portal URL from step 5 |
| SSO region | the region where you enabled Identity Center (step 1) |
| SSO registration scopes | press Enter (`sso:account:access`) |
| *(browser opens: sign in and allow access)* | |
| Account | choose **aip-sandbox** |
| Role | choose **AdministratorAccess** |
| CLI default client Region | `us-east-1` |
| CLI default output format | `json` |

From then on, start each working day with:

```
aws sso login --profile aip-sandbox
aws sts get-caller-identity --profile aip-sandbox     # should show the sandbox account
```

Docs: [Configure IAM Identity Center authentication with the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html)

---

## Path B: simple account with `aws login`

Simple accounts don't have IAM Identity Center or Organizations. The AWS CLI user guide recommends signing in
with your console credentials instead.

1. **Set the spend limit** as shown in lecture 2. $20 is the minimum.
   ([docs](https://docs.aws.amazon.com/accounts/latest/reference/create-spend-limit.html))
2. **Don't work as the root user.** Create an IAM user with console access and attach **AdministratorAccess**
   for the sandbox. An IAM user that isn't an administrator needs the **SignInLocalDevelopmentAccess** managed
   policy to use `aws login`. Register an MFA device for the user, then sign in to the console as that user.
3. Create the profile and sign in:

```
aws login --profile aip-sandbox
```

The CLI asks for a region (answer `us-east-1`) and opens the browser. Choose your console session or sign in.
The credentials refresh automatically for up to 12 hours, or your IAM user's session duration if that is
shorter. After that, run `aws login --profile aip-sandbox` again. `aws logout --profile aip-sandbox` signs
you out.

```
aws sts get-caller-identity --profile aip-sandbox
```

Docs: [Login for AWS local development using console credentials](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sign-in.html)

---

## Either path: use the profile in the labs

```
export AWS_PROFILE=aip-sandbox        # PowerShell: $env:AWS_PROFILE = "aip-sandbox"
```

Never put access keys in `~/.aws/credentials` for this course. If you have old long-term keys there, they
are what `aws` uses whenever no profile is set, so double-check with `aws sts get-caller-identity` before
running a lab.
