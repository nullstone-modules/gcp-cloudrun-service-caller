// Grant the caller app's service account permission to invoke the connected Cloud Run service.
resource "google_cloud_run_v2_service_iam_member" "invoker" {
  project  = local.service_project
  location = local.service_region
  name     = local.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${local.service_account_email}"
}
