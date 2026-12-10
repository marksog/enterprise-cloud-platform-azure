# ============================================================
# MODEL INFERENCE ACCESS
# ============================================================

resource "azurerm_role_assignment" "inference_user" {
  for_each = var.inference_principals

  scope                = azurerm_cognitive_account.this.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = each.value
}