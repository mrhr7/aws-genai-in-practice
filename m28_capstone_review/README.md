# 9.5 Capstone Architecture Review: Ops Copilot End to End

This lecture puts the whole course together. It follows Ops Copilot's complete architecture request by request, reviews it against the Well-Architected Generative AI Lens, and maps every decision back to the lecture that taught it.

## What you'll learn

- Ops Copilot's complete architecture, and one request through it from end to end
- A review against the six pillars of the Generative AI Lens
- Standard components other teams can reuse: Terraform modules, a guardrail baseline and a GenAI gateway
- A delivery pipeline with plan on pull request, apply on merge and an evaluation quality gate

**Exam focus:** AIP-C01 tasks 1.1 and 2.3  
**Hands-on:** Lab L14 builds the capstone and its CI/CD pipeline.

## Files

- [`ops-copilot.drawio`](./ops-copilot.drawio)
- [`ops-copilot.drawio.png`](./ops-copilot.drawio.png)

## Notes

**Architecture diagram:** [`ops-copilot.drawio`](./ops-copilot.drawio) shows Ops Copilot end to end, the
five steps of one request, and the Lab L14 delivery pipeline, with the official AWS Architecture Icons.
Open it in the [draw.io](https://www.drawio.com/) desktop app or at [app.diagrams.net](https://app.diagrams.net/)
to edit it or export it as PNG, SVG or PDF.

## Official documentation

- [Content Domain 1: Foundation Model Integration, Data Management, and Compliance](https://docs.aws.amazon.com/aws-certification/latest/ai-professional-01/ai-professional-01-domain1.html)
- [Generative AI Lens - AWS Well-Architected Framework - Generative AI Lens](https://docs.aws.amazon.com/wellarchitected/latest/generative-ai-lens/generative-ai-lens.html)
- [Using lenses in AWS WA Tool - AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/userguide/lenses.html)
- [Best practices for using the Terraform AWS Provider - AWS Prescriptive Guidance](https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/introduction.html)
- [Configuring OpenID Connect in Amazon Web Services - GitHub Docs](https://docs.github.com/en/actions/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
- [What Is Service Catalog? - AWS Service Catalog](https://docs.aws.amazon.com/servicecatalog/latest/adminguide/introduction.html)
- [Guidance for Multi-Provider Generative AI Gateway on AWS](https://docs.aws.amazon.com/solutions/multi-provider-generative-ai-gateway-on-aws/)
- [How Formula 1 uses generative AI to accelerate race-day issue resolution - AWS](https://aws.amazon.com/blogs/machine-learning/how-formula-1-uses-generative-ai-to-accelerate-race-day-issue-resolution/)

---
[Back to the course index](../README.md)
