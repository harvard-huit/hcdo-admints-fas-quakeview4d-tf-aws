#!/bin/bash

# Set hostname (rendered by templatefile from var.domain_name)
hostnamectl set-hostname ${hostname}
