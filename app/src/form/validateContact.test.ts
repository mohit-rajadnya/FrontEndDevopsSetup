import { describe, expect, it } from 'vitest'
import { LIMITS, validateContact } from './validateContact.ts'

const valid = {
  name: 'Asha',
  email: 'asha@example.com',
  message: 'Hello there, team!',
}

const allMissing = {
  name: 'Enter your name.',
  email: 'Enter your email address.',
  message: 'Enter a message.',
}

describe('validateContact', () => {
  it('accepts valid values', () => {
    expect(validateContact(valid)).toEqual({})
  })

  it('asks for every field when the form is empty', () => {
    expect(validateContact({ name: '', email: '', message: '' })).toEqual(
      allMissing,
    )
  })

  it('treats spaces only as empty', () => {
    expect(
      validateContact({ name: '   ', email: ' ', message: '    ' }),
    ).toEqual(allMissing)
  })

  it('rejects an email without a domain', () => {
    expect(validateContact({ ...valid, email: 'asha@' }).email).toBe(
      'Enter an email address like name@example.com.',
    )
  })

  it('rejects a name that is too short', () => {
    expect(validateContact({ ...valid, name: 'A' }).name).toMatch(/2 to 80/)
  })

  it('rejects a message that is too long', () => {
    const message = 'x'.repeat(LIMITS.messageMax + 1)
    expect(validateContact({ ...valid, message }).message).toMatch(
      /10 to 1000/,
    )
  })
})
