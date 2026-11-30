# Amazon Bedrock Data Automation: turns PDFs into clean Markdown text, page by page.
resource "aws_bedrockdataautomation_project" "docs" {
  name        = "ops-copilot-docs"
  description = "Ops Copilot: PDF postmortems to Markdown"

  standard_output_configuration {
    document {
      extraction {
        granularity {
          types = ["DOCUMENT", "PAGE"]
        }
        bounding_box {
          state = "DISABLED"
        }
      }
      generative_field {
        state = "DISABLED" # no summaries: we only need the text
      }
      output_format {
        text_format {
          types = ["MARKDOWN"]
        }
        additional_file_format {
          state = "DISABLED"
        }
      }
    }
  }
}
