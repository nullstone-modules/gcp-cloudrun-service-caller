output "env" {
  description = "Environment variables injected into the caller app."
  value = [
    {
      name  = "CLOUDRUN_SERVICE_URL"
      value = local.service_url
    },
    {
      name = "CLOUDRUN_SERVICE_AUDIENCE"
      value = local.service_audience
    }
  ]
}
