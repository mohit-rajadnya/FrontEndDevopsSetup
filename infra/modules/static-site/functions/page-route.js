// CloudFront Function, run on every viewer request of the default behaviour.
// Page routes (/, /form, /status) are not files. They have no extension, so they
// go to the app's index.html. Paths with an extension (/config.json, /favicon.svg)
// pass through unchanged, so a missing file is still a real 404, not the home page.
function handler(event) {
  var request = event.request;
  var lastPart = request.uri.split('/').pop();

  if (lastPart.indexOf('.') === -1) {
    request.uri = '/index.html';
  }

  return request;
}
