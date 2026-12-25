# Automated Database Schema Deployment and Validation Using CI/CD

## Overview

A DevOps project that automates PostgreSQL database schema
management using Flyway, Docker and GitHub Actions.

## Problem Statement

Manual database deployments introduce schema inconsistencies,
incorrect migration ordering, human errors and data loss risks.

This project addresses these challenges through version-controlled
database migrations and automated deployment validation.

## Technology Stack

- PostgreSQL 17
- Flyway Community Edition 11
- Docker
- Docker Compose
- Git and GitHub
- GitHub Actions
- Bash
- Ubuntu WSL

## Implemented Features

- Isolated testing and simulated production databases
- Persistent Docker storage
- Version-controlled SQL migrations
- Migration checksum validation
- Database integrity constraints
- Transaction rollback testing
- Database performance indexing

## Planned Features

- Automated CI pipeline
- Migration validation on pull requests
- Automated database backups
- Automated production deployment
- Failure detection and recovery

## Database Schema

- Customers
- Products
- Orders
- Order Items
- Payments

## Project Status

Under development.
