locals {
  common_tags = merge(
    var.tags,
    {
      platform    = "sog"
      environment = "shared"
      managed_by  = "terraform"
      component   = "ai-inference"
    }
  )
}