import { render, screen, fireEvent } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import App from '../App';

describe('CloudForge Next — College IT Department Portal', () => {
  it('renders department title, environment indicator, and release version', () => {
    render(<App />);
    expect(screen.getByRole('heading', { name: /Department of Information Technology/i })).toBeInTheDocument();
    expect(screen.getByTestId('env-badge')).toHaveTextContent(/ENV:/i);
    expect(screen.getByTestId('version-badge')).toHaveTextContent(/Release v/i);
  });

  it('navigates across all required department sections', () => {
    render(<App />);

    const sections = [
      { nav: 'About', heading: /About the Department/i },
      { nav: 'Faculty', heading: /Faculty Directory/i },
      { nav: 'Notices', heading: /Official Notices/i },
      { nav: 'Events', heading: /Department Events/i },
      { nav: 'Placements', heading: /Placements/i },
      { nav: 'Contact', heading: /Contact the Department/i },
    ];

    for (const section of sections) {
      fireEvent.click(screen.getByRole('button', { name: section.nav }));
      expect(screen.getByRole('heading', { name: section.heading })).toBeInTheDocument();
    }
  });

  it('submits the contact inquiry form and shows confirmation', () => {
    render(<App />);
    fireEvent.click(screen.getByRole('button', { name: 'Contact' }));

    fireEvent.change(screen.getByLabelText(/Full Name/i), { target: { value: 'Aarav Sharma' } });
    fireEvent.change(screen.getByLabelText(/Email Address/i), {
      target: { value: 'aarav@niet-campus.edu.in' },
    });
    fireEvent.change(screen.getByLabelText(/Message/i), {
      target: { value: 'Requesting syllabus details for Cloud & DevOps.' },
    });

    fireEvent.click(screen.getByRole('button', { name: /Submit Inquiry/i }));
    expect(screen.getByRole('alert')).toHaveTextContent(/Thank you!/i);
  });
});
