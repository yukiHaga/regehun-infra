variable "my_ipv4_list" {
  description = "許可する自分のIPv4アドレス"
  type        = list(string)
  default     = []
}
