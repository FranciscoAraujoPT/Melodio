import nodemailer from 'nodemailer';
import type { FastifyBaseLogger } from 'fastify';
import type { Config } from './config.ts';

export interface Mailer {
  send(to: string, subject: string, text: string): Promise<void>;
}

/**
 * Sends email through SMTP_URL. Without it (local development) the message
 * is written to the server log instead, so flows can still be tested.
 */
export function createMailer(config: Config, log: FastifyBaseLogger): Mailer {
  if (!config.mail.smtpUrl) {
    return {
      async send(to, subject, text) {
        log.warn({ to, subject, text }, 'email not sent (SMTP_URL is not set)');
      },
    };
  }
  const transport = nodemailer.createTransport(config.mail.smtpUrl);
  return {
    async send(to, subject, text) {
      await transport.sendMail({ from: config.mail.from, to, subject, text });
    },
  };
}
