// The Cloud Run service that this app is allowed to call.
data "ns_connection" "app" {
  name     = "app"
  contract = "app/gcp/cloudrun"
}

locals {
  service_project  = data.ns_connection.app.outputs.project_id
  service_region   = data.ns_connection.app.outputs.region
  service_name     = data.ns_connection.app.outputs.service_name
  service_url      = data.ns_connection.app.outputs.service_uri
  service_audience = data.ns_connection.app.outputs.service_audience
}
