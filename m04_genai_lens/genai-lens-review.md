# Review a workload with the Generative AI Lens

This is the click-by-click guide for the lecture "Designing GenAI Solutions". The AWS Well-Architected Tool has no
extra charge. A review creates no billable resources.

## 1. Get the lens file

The lens is the file `generative-ai-lens.json`, next to this guide. AWS publishes it under the MIT-0 license
(copyright Amazon.com, Inc. or its affiliates); this is an unchanged copy from December 2026.

The lens itself is documented here:
<https://docs.aws.amazon.com/wellarchitected/latest/generative-ai-lens/generative-ai-lens.html>

## 2. Import it as a custom lens

1. Open the [AWS Well-Architected Tool console](https://console.aws.amazon.com/wellarchitected/).
2. In the left navigation pane, choose **Custom lenses**, then **Create custom lens**.
3. Choose **Choose file** and select `generative-ai-lens.json`. A custom lens can't exceed 500 KB.
4. Choose **Submit & Preview** to look through it, or **Submit**.

The lens is now in **DRAFT** status. You can have up to 15 custom lenses in an account.
([docs](https://docs.aws.amazon.com/wellarchitected/latest/userguide/lenses-create.html))

## 3. Publish it

1. In **Custom lenses**, select the lens and choose **Publish lens**.
2. Enter a version name, for example `1.0`, and choose **Publish custom lens**.

Only a **PUBLISHED** lens can be applied to workloads or shared with other AWS accounts.
([docs](https://docs.aws.amazon.com/wellarchitected/latest/userguide/lenses-publish.html))

## 4. Review a workload

1. Choose **Workloads**, then **Define workload**. Enter a name (for example `ops-copilot`), a description, the
   environment and the Regions.
2. Apply the **AWS Well-Architected Framework** lens and your published **Generative AI Lens**.
3. Answer the lens questions pillar by pillar. The tool lists high and medium risks and an improvement plan.
4. Save a **milestone** after the review, so you can compare the next review with it.

## Scoping Ops Copilot (from the lecture)

| Scoping question | Our answer |
|---|---|
| The business problem | Slow root-cause triage during incidents |
| How we measure success | Time to first triage, answers that cite evidence |
| Off-the-shelf or customized? | Off-the-shelf models, plus RAG and tools |
| One model or several? | Small models for simple steps, a stronger one to reason |
| Biggest risk | Excessive agency: tools are read-only, a human approves actions |
| Cost drivers | Prompt length and agent loops, capped from day one |
