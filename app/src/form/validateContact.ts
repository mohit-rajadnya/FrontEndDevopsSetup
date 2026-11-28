// The contact form's rules, as a plain function with no React in it.
// That keeps the rules cheap to unit-test (part 5), and CI runs those tests on every pull request.

export type ContactValues = {
  name: string
  email: string
  message: string
}

// One error message per field that fails. An empty object means the form is valid.
export type ContactErrors = Partial<Record<keyof ContactValues, string>>

export const LIMITS = {
  nameMin: 2,
  nameMax: 80,
  messageMin: 10,
  messageMax: 1000,
} as const

// Deliberately simple: something@something.something, with no spaces.
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

export function validateContact(values: ContactValues): ContactErrors {
  const errors: ContactErrors = {}
  const name = values.name.trim()
  const email = values.email.trim()
  const message = values.message.trim()

  if (name.length === 0) {
    errors.name = 'Enter your name.'
  } else if (name.length < LIMITS.nameMin || name.length > LIMITS.nameMax) {
    errors.name = `Name must be ${LIMITS.nameMin} to ${LIMITS.nameMax} characters.`
  }

  if (email.length === 0) {
    errors.email = 'Enter your email address.'
  } else if (!EMAIL_PATTERN.test(email)) {
    errors.email = 'Enter an email address like name@example.com.'
  }

  if (message.length === 0) {
    errors.message = 'Enter a message.'
  } else if (
    message.length < LIMITS.messageMin ||
    message.length > LIMITS.messageMax
  ) {
    errors.message = `Message must be ${LIMITS.messageMin} to ${LIMITS.messageMax} characters.`
  }

  return errors
}
