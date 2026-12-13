const baseUrl = 'http://localhost:3000' // DevSkim: ignore DS162092 - the dummy app started by this workflow
const urls = require('./urls.json').map((path) => baseUrl + path)

// Pages where axe reports a false-positive color-contrast issue: the NHS radio/checkbox
// control is drawn with a ::before/::after pseudo element on the label, so axe cannot
// determine the label's background and bails out. The label text itself passes.
// Revisit this ignore whenever the nhsuk/govuk frontend gems are bumped (see the tracking
// ticket) in case a newer axe/component version resolves it.
const contrastFalsePositivePaths = [
  '/assistants/new',
  '/components/checkboxes',
  '/components/radios'
]

// Builds the pa11y-ci config for one WCAG standard, ignoring the given contrast rules on the pages above.
module.exports = (standard, contrastRules) => ({
  defaults: {
    chromeLaunchConfig: {
      executablePath: process.env.CHROME_PATH,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage'
      ]
    },
    runners: [
      'axe'
    ],
    standard
  },
  urls: urls.map((url) =>
    contrastFalsePositivePaths.some((path) => url.endsWith(path))
      ? { url, ignore: contrastRules }
      : url
  )
})
