const axios = require("axios").default;
const qs = require("qs");

/// Start Stripe Group Code

function createStripeGroup() {
  return {
    baseUrl: `https://api.stripe.com/v1`,
    headers: {
      Authorization: `Bearer ${process.env.STRIPE_TEST_SECRET_KEY}`,
      "Content-Type": `application/x-www-form-urlencoded`,
    },
  };
}

async function _accountCall(context, ffVariables) {
  if (!context.auth) {
    return _unauthenticatedResponse;
  }
  var businessType = ffVariables["businessType"];
  var type = ffVariables["type"];
  var country = ffVariables["country"];
  var email = ffVariables["email"];
  const stripeGroup = createStripeGroup();

  var url = `${stripeGroup.baseUrl}/accounts`;
  var headers = {
    Authorization: `Bearer ${process.env.STRIPE_TEST_SECRET_KEY}`,
    "Content-Type": `application/x-www-form-urlencoded`,
  };
  var params = {
    business_type: businessType,
    type: type,
    country: country,
    email: email,
  };
  var ffApiRequestBody = undefined;

  return makeApiRequest({
    method: "post",
    url,
    headers,
    body: createBody({
      headers,
      params,
      body: ffApiRequestBody,
      bodyType: "X_WWW_FORM_URL_ENCODED",
    }),
    returnBody: true,
    isStreamingApi: false,
  });
}

async function _createAccountLinkCall(context, ffVariables) {
  if (!context.auth) {
    return _unauthenticatedResponse;
  }
  var account = ffVariables["account"];
  var type = ffVariables["type"];
  var refreshUrl = ffVariables["refreshUrl"];
  var returnUrl = ffVariables["returnUrl"];
  const stripeGroup = createStripeGroup();

  var url = `${stripeGroup.baseUrl}/account_links`;
  var headers = {
    Authorization: `Bearer ${process.env.STRIPE_TEST_SECRET_KEY}`,
    "Content-Type": `application/x-www-form-urlencoded`,
  };
  var params = {
    account: account,
    type: type,
    refresh_url: refreshUrl,
    return_url: returnUrl,
  };
  var ffApiRequestBody = undefined;

  return makeApiRequest({
    method: "post",
    url,
    headers,
    body: createBody({
      headers,
      params,
      body: ffApiRequestBody,
      bodyType: "X_WWW_FORM_URL_ENCODED",
    }),
    returnBody: true,
    isStreamingApi: false,
  });
}

async function _retriveAccountInformationCall(context, ffVariables) {
  if (!context.auth) {
    return _unauthenticatedResponse;
  }
  var accountID = ffVariables["accountID"];
  const stripeGroup = createStripeGroup();

  var url = `${stripeGroup.baseUrl}/accounts/${accountID}`;
  var headers = {
    Authorization: `Bearer ${process.env.STRIPE_TEST_SECRET_KEY}`,
    "Content-Type": `application/x-www-form-urlencoded`,
  };
  var params = {};
  var ffApiRequestBody = undefined;

  return makeApiRequest({
    method: "get",
    url,
    headers,
    params,
    returnBody: true,
    isStreamingApi: false,
  });
}

async function _sessionsCall(context, ffVariables) {
  var connectedAccount = ffVariables["connectedAccount"];
  var cancelUrl = ffVariables["cancelUrl"];
  var successUrl = ffVariables["successUrl"];
  var currency = ffVariables["currency"];
  var productName = ffVariables["productName"];
  var unitAmount = ffVariables["unitAmount"];
  var quantity = ffVariables["quantity"];
  const stripeGroup = createStripeGroup();

  var url = `${stripeGroup.baseUrl}/checkout/sessions`;
  var headers = {
    Authorization: `Bearer ${process.env.STRIPE_TEST_SECRET_KEY}`,
    "Content-Type": `application/x-www-form-urlencoded`,
    "Stripe-Account": `${connectedAccount}`,
  };
  var params = {
    cancel_url: cancelUrl,
    success_url: successUrl,
    "line_items[0][price_data][currency]": currency,
    "line_items[0][price_data][product_data][name]": productName,
    "line_items[0][price_data][unit_amount]": unitAmount,
    "line_items[0][quantity]": quantity,
    mode: `payment`,
  };
  var ffApiRequestBody = undefined;

  return makeApiRequest({
    method: "post",
    url,
    headers,
    body: createBody({
      headers,
      params,
      body: ffApiRequestBody,
      bodyType: "X_WWW_FORM_URL_ENCODED",
    }),
    returnBody: true,
    isStreamingApi: false,
  });
}

/// End Stripe Group Code

/// Helper functions to route to the appropriate API Call.

async function makeApiCall(context, data) {
  var callName = data["callName"] || "";
  var variables = data["variables"] || {};

  const callMap = {
    AccountCall: _accountCall,
    CreateAccountLinkCall: _createAccountLinkCall,
    RetriveAccountInformationCall: _retriveAccountInformationCall,
    SessionsCall: _sessionsCall,
  };

  if (!(callName in callMap)) {
    return {
      statusCode: 400,
      error: `API Call "${callName}" not defined as private API.`,
    };
  }

  var apiCall = callMap[callName];
  var response = await apiCall(context, variables);
  return response;
}

async function makeApiRequest({
  method,
  url,
  headers,
  params,
  body,
  returnBody,
  isStreamingApi,
}) {
  return axios
    .request({
      method: method,
      url: url,
      headers: headers,
      params: params,
      responseType: isStreamingApi ? "stream" : "json",
      ...(body && { data: body }),
    })
    .then((response) => {
      return {
        statusCode: response.status,
        headers: response.headers,
        ...(returnBody && { body: response.data }),
        isStreamingApi: isStreamingApi,
      };
    })
    .catch(function (error) {
      return {
        statusCode: error.response.status,
        headers: error.response.headers,
        ...(returnBody && { body: error.response.data }),
        error: error.message,
      };
    });
}

const _unauthenticatedResponse = {
  statusCode: 401,
  headers: {},
  error: "API call requires authentication",
};

function createBody({ headers, params, body, bodyType }) {
  switch (bodyType) {
    case "JSON":
      headers["Content-Type"] = "application/json";
      return body;
    case "TEXT":
      headers["Content-Type"] = "text/plain";
      return body;
    case "X_WWW_FORM_URL_ENCODED":
      headers["Content-Type"] = "application/x-www-form-urlencoded";
      return qs.stringify(params);
  }
}

module.exports = { makeApiCall };
