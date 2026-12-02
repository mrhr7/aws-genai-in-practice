# The knowledge base, its service role, and the S3 data source it ingests.
data "aws_caller_identity" "me" {}

locals {
  kb_arns = "arn:aws:bedrock:${var.region}:${data.aws_caller_identity.me.account_id}:knowledge-base/*"
}

resource "aws_iam_role" "kb" {
  name = "ops-copilot-kb"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { # only knowledge bases in this account may use the role
        StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.me.account_id }
        ArnLike      = { "aws:SourceArn" = local.kb_arns }
      }
    }]
  })
}

resource "aws_iam_role_policy" "kb" {
  role = aws_iam_role.kb.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "s3:ListBucket", Resource = aws_s3_bucket.docs.arn },
      { Effect = "Allow", Action = "s3:GetObject", Resource = "${aws_s3_bucket.docs.arn}/*" },
      {
        Effect   = "Allow", Action = "bedrock:InvokeModel",
        Resource = "arn:aws:bedrock:${var.region}::foundation-model/${var.embedding_model}"
      },
      {
        Effect   = "Allow",
        Action   = ["s3vectors:PutVectors", "s3vectors:GetVectors", "s3vectors:DeleteVectors", "s3vectors:QueryVectors", "s3vectors:GetIndex"],
        Resource = aws_s3vectors_index.runbooks.index_arn
      },
      # Reranking runs as the knowledge base, so the knowledge base's role needs the reranker
      { Effect = "Allow", Action = "bedrock:Rerank", Resource = "*" },
      {
        Effect   = "Allow", Action = "bedrock:InvokeModel",
        Resource = "arn:aws:bedrock:${var.region}::foundation-model/${var.rerank_model}"
      },
    ]
  })
}

resource "aws_bedrockagent_knowledge_base" "ops" {
  name     = "ops-copilot-kb"
  role_arn = aws_iam_role.kb.arn

  knowledge_base_configuration {
    type = "VECTOR"
    vector_knowledge_base_configuration {
      embedding_model_arn = "arn:aws:bedrock:${var.region}::foundation-model/${var.embedding_model}"
      embedding_model_configuration {
        bedrock_embedding_model_configuration {
          dimensions          = var.dimensions
          embedding_data_type = "FLOAT32"
        }
      }
    }
  }

  storage_configuration {
    type = "S3_VECTORS"
    s3_vectors_configuration {
      index_arn = aws_s3vectors_index.runbooks.index_arn
    }
  }

  depends_on = [aws_iam_role_policy.kb] # the role must work before Bedrock checks it
}

resource "aws_bedrockagent_data_source" "docs" {
  knowledge_base_id    = aws_bedrockagent_knowledge_base.ops.id
  name                 = "runbooks-and-postmortems"
  data_deletion_policy = "DELETE" # deleting the data source also deletes its vectors

  data_source_configuration {
    type = "S3"
    s3_configuration {
      bucket_arn = aws_s3_bucket.docs.arn
    }
  }

  vector_ingestion_configuration {
    chunking_configuration {
      chunking_strategy = "FIXED_SIZE"
      fixed_size_chunking_configuration {
        max_tokens         = 300 # about one runbook section
        overlap_percentage = 20  # neighbours share a little text, so no sentence is cut off from its context
      }
    }
  }
}
