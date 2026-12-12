#!/usr/bin/env node

// @(#) extract non-ASF links when loading a page

module.paths.push('/usr/lib/node_modules')

const puppeteer = require('puppeteer');

const target = process.argv[2] || 'https://apache.org/';
const inithost = new URL(target).host;

const option = process.argv[3] || '';

// TODO: derive from the list at:
// https://raw.githubusercontent.com/apache/privacy-website/main/policies/asf-domains.md

const asfdomains = [
    "any23.com",
    "any23.org",
    "apache-extras.org",
    "apache.org",
    "apachecon.com",
    "apachecon.org",
    "apacheextras.org",
    "apachextras.org",
    "cloudstack.com",
    "cloudstack.org",
    "codehaus.org",
    "communityovercode.org",
    "couchapp.com",
    "couchapp.org",
    "couchhack.org",
    "deltaspike.org",
    "feathercast.org",
    "freemarker.org",
    "gremlint.com",
    "groovy-lang.org",
    "ignite.run",
    "jclouds.com",
    "jclouds.net",
    "jclouds.org",
    "jspwiki.org",
    "libcloud.com",
    "libcloud.net",
    "libcloud.org",
    "modssl.com",
    "modssl.net",
    "myfaces.org",
    "netbeans.org",
    "ofbiz.org",
    "openoffice.org",
    "openwhisk.com",
    "openwhisk.net",
    "openwhisk.org",
    "projectgeode.org",
    "qi4j.org",
    "spamassassin.org",
    "subversion.com",
    "subversion.net",
    "subversion.org",
    "tinkerpop.com"
];

function isASFhost(host) {
  return host == '' ||
         asfdomains.includes(host) ||
         asfdomains.includes(host.split('.').slice(-2).join('.')) // last two segments
}
if (!isASFhost(inithost)) {
  throw new Error("Only ASF hosts are supported - saw " + inithost);
}

function getHost(url) {
  return new URL(url).host;
}

(async () => {
  // new fails with:
  // Error: Failed to launch the browser process!
  // chrome_crashpad_handler: --database is required
  // Need executablePath on later versions of Ubuntu
  const browser = await puppeteer.launch({headless: "old", executablePath: '/opt/google/chrome/chrome'});
  const page = await browser.newPage();
  await page.setRequestInterception(true);
  // capture CSP messages (these are ERRORs)
  page.on('console', message => {
      let type = message.type().toUpperCase();
      if (type != 'LOG') { // don't want logs
        console.log(`${type} ${message.text()}`);
      }
  });
  page.on('request', (interceptedRequest) => {
    // already handled?
    if (interceptedRequest.isInterceptResolutionHandled()) return;

    const url = interceptedRequest.url();
    if (url == target) {
      // must allow this through
      interceptedRequest.continue();
    } else {
      let host = new URL(url).host
      if (!isASFhost(host)) {
        // don't visit non-ASF hosts unless requested
        if (option == 'all') {
          console.log(url);
          interceptedRequest.continue();
        } else if (option == 'allref') {
          let ini = interceptedRequest.initiator();
          if (ini) {
            let iniurl = ini.url;
            if (!iniurl && ini.stack) {
              iniurl = ini.stack.callFrames[0].url;
            }
            if (iniurl && inithost != getHost(iniurl)) { // second level
              console.log(url + ' <= ' + iniurl);
            } else {
              console.log(url);
            }
          } else { // seems to occur with captcha failures
              console.log(url + ' NAK');
          }
          interceptedRequest.continue();
        } else {
          if (option == 'showurl') {
            console.log(url);
          } else {
            console.log(host);
          }
          interceptedRequest.abort();
        }
      } else {
        // Need to visit at least an initial redirect
        interceptedRequest.continue();
      }
    }
  });
  // Must be less than timeout in site-scan.rb
  let result = await page.goto(target, { waitUntil: 'domcontentloaded', timeout: 60_000 });
  let status = result.status();
  if (status && status != 200) {
    let url = result.url();
    let error = `Status ${status} for ${url}`;
    throw new Error(error);
  }
  await browser.close();
})();
