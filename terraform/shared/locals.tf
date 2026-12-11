locals {
  common_tags = merge(
    var.tags,
    {
      Environment = "shared"
      Owner       = "platform-engineering"
      CostCenter  = "platform"

      platform   = "sog"
      managed_by = "terraform"
      component  = "ai-inference"
    }
  )
}