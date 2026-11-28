import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { describe, expect, it } from 'vitest'
import { FormPage } from './FormPage.tsx'

describe('FormPage', () => {
  it('shows an error for every empty field', async () => {
    const user = userEvent.setup()
    render(<FormPage />)

    await user.click(screen.getByRole('button', { name: 'Send' }))

    expect(screen.getByText('Enter your name.')).toBeInTheDocument()
    expect(screen.getByText('Enter your email address.')).toBeInTheDocument()
    expect(screen.getByText('Enter a message.')).toBeInTheDocument()
  })

  it('thanks the user when every field is valid', async () => {
    const user = userEvent.setup()
    render(<FormPage />)

    await user.type(screen.getByLabelText('Name'), 'Asha')
    await user.type(screen.getByLabelText('Email'), 'asha@example.com')
    await user.type(screen.getByLabelText('Message'), 'Hello there, team!')
    await user.click(screen.getByRole('button', { name: 'Send' }))

    expect(screen.getByRole('status')).toHaveTextContent('Thanks, Asha.')
  })
})
