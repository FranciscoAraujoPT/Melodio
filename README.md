# Melodio

A new Flutter project.

## Getting Started

FlutterFlow projects are built to run on the Flutter _stable_ release.

## Firebase Functions secrets

The Stripe secret keys are not stored in the repo. Before deploying the
functions, copy `firebase/functions/.env.example` to `firebase/functions/.env`
(git-ignored) and fill in `STRIPE_SECRET_KEY` and `STRIPE_TEST_SECRET_KEY`.
