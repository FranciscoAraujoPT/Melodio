/// App-wide settings, in one place. Override at build time with
/// --dart-define=NAME=value (e.g. for a staging build).
library;

/// Where "Contactar" and "Reportar utilizador" send email.
const supportEmail = String.fromEnvironment(
  'SUPPORT_EMAIL',
  defaultValue: 'francisco.g.calado.araujo@gmail.com',
);

/// Public address of the web app, used in shared profile links.
const appUrl = String.fromEnvironment('APP_URL', defaultValue: 'https://melodio.app');

/// Google Maps/Places keys (restrict them by app id / HTTP referrer in the
/// Google Cloud console). They used to be repeated in five widgets.
const googleMapsKeyIos = String.fromEnvironment(
  'GOOGLE_MAPS_KEY_IOS',
  defaultValue: 'AIzaSyDtfrG3DVezLbJt2vELUEQmEjJBRAst0TI',
);
const googleMapsKeyAndroid = String.fromEnvironment(
  'GOOGLE_MAPS_KEY_ANDROID',
  defaultValue: 'AIzaSyBqnCBTuBKseg7LDd04JPxXABKUUM6zkI0',
);
const googleMapsKeyWeb = String.fromEnvironment(
  'GOOGLE_MAPS_KEY_WEB',
  defaultValue: 'AIzaSyAMpVykc7HEWGk_MsNtJ3PNmhDkmcCT-tI',
);
