import { useState } from 'react';
import {
  DEPARTMENT_INFO,
  EVENTS,
  FACULTY_LIST,
  HIGHLIGHTS,
  NOTICES,
  PLACEMENT_STATS,
} from './data/departmentData';

const NAV_ITEMS = [
  { id: 'home', label: 'Home' },
  { id: 'about', label: 'About' },
  { id: 'faculty', label: 'Faculty' },
  { id: 'notices', label: 'Notices' },
  { id: 'events', label: 'Events' },
  { id: 'placements', label: 'Placements' },
  { id: 'contact', label: 'Contact' },
];

export default function App() {
  const [activeTab, setActiveTab] = useState('home');
  const [menuOpen, setMenuOpen] = useState(false);
  const [contactSubmitted, setContactSubmitted] = useState(false);
  const [formData, setFormData] = useState({ name: '', email: '', message: '' });

  const appVersion = import.meta.env.VITE_APP_VERSION || '1.0.0';
  const deployEnv = (import.meta.env.VITE_DEPLOY_ENV || 'local').toLowerCase();
  const buildSha = import.meta.env.VITE_BUILD_SHA || 'dev';

  const envBadgeClass =
    deployEnv === 'production'
      ? 'badge badge-env-production'
      : deployEnv === 'staging'
        ? 'badge badge-env-staging'
        : 'badge badge-env-local';

  const handleNavClick = (tabId) => {
    setActiveTab(tabId);
    setMenuOpen(false);
  };

  const handleContactSubmit = (event) => {
    event.preventDefault();
    if (!formData.name.trim() || !formData.email.trim() || !formData.message.trim()) {
      return;
    }
    setContactSubmitted(true);
    setFormData({ name: '', email: '', message: '' });
  };

  return (
    <div className="app-shell">
      {/* Deployment Environment & Release Version Bar */}
      <div className="env-bar" role="status" aria-label="Deployment status">
        <span>
          {DEPARTMENT_INFO.collegeName} — {DEPARTMENT_INFO.departmentName}
        </span>
        <div className="env-badges">
          <span className={envBadgeClass} data-testid="env-badge">
            ENV: {deployEnv.toUpperCase()}
          </span>
          <span className="badge badge-version" data-testid="version-badge">
            Release v{appVersion}
          </span>
          <span className="badge badge-version">Build: {buildSha}</span>
        </div>
      </div>

      {/* Navigation */}
      <header className="navbar">
        <div className="nav-inner">
          <button
            type="button"
            className="brand"
            onClick={() => handleNavClick('home')}
            aria-label="Go to Home"
          >
            <div className="brand-mark">IT</div>
            <div>
              <div className="brand-title">{DEPARTMENT_INFO.departmentName}</div>
              <div className="brand-sub">{DEPARTMENT_INFO.accredited}</div>
            </div>
          </button>

          <button
            type="button"
            className="nav-toggle"
            aria-label="Toggle navigation menu"
            aria-expanded={menuOpen}
            onClick={() => setMenuOpen((prev) => !prev)}
          >
            ☰ Menu
          </button>

          <nav aria-label="Primary navigation">
            <ul className={`nav-links ${menuOpen ? 'open' : ''}`}>
              {NAV_ITEMS.map((item) => (
                <li key={item.id}>
                  <button
                    type="button"
                    className={`nav-btn ${activeTab === item.id ? 'active' : ''}`}
                    onClick={() => handleNavClick(item.id)}
                  >
                    {item.label}
                  </button>
                </li>
              ))}
            </ul>
          </nav>
        </div>
      </header>

      {/* Main Content */}
      <main className="main-content">
        {activeTab === 'home' && (
          <section aria-labelledby="home-heading">
            <div className="hero">
              <span className="hero-kicker">
                Est. {DEPARTMENT_INFO.established} • {DEPARTMENT_INFO.accredited}
              </span>
              <h1 id="home-heading">{DEPARTMENT_INFO.departmentName}</h1>
              <p>{DEPARTMENT_INFO.tagline}</p>
              <div className="hero-actions">
                <button
                  type="button"
                  className="btn-primary"
                  onClick={() => handleNavClick('notices')}
                >
                  View Latest Notices
                </button>
                <button
                  type="button"
                  className="btn-secondary"
                  onClick={() => handleNavClick('placements')}
                >
                  Placement Highlights
                </button>
              </div>
            </div>

            <div className="stats-grid">
              {HIGHLIGHTS.map((item) => (
                <div className="stat-card" key={item.label}>
                  <div className="stat-value">{item.value}</div>
                  <div className="stat-label">{item.label}</div>
                </div>
              ))}
            </div>

            <div className="section-header">
              <h2>Department Highlights</h2>
              <p>Academic excellence, cloud-native labs, and industry-aligned curriculum.</p>
            </div>

            <div className="card-grid">
              <article className="card">
                <span className="tag">Infrastructure</span>
                <h3>Cloud & DevOps Research Lab</h3>
                <p className="card-muted">
                  Dedicated 60-seat lab equipped for AWS, Terraform, CI/CD pipelines, and Kubernetes
                  capstone projects.
                </p>
              </article>
              <article className="card">
                <span className="tag">Curriculum</span>
                <h3>Outcome-Based Education</h3>
                <p className="card-muted">
                  Honours tracks in Cloud Architecture, DevSecOps, Full-Stack Systems, and Applied
                  Machine Learning.
                </p>
              </article>
              <article className="card">
                <span className="tag">Industry Connect</span>
                <h3>100% Internship Mentorship</h3>
                <p className="card-muted">
                  Structured pre-placement bootcamps, alumni mock interviews, and sponsored
                  industrial projects.
                </p>
              </article>
            </div>
          </section>
        )}

        {activeTab === 'about' && (
          <section aria-labelledby="about-heading">
            <div className="section-header">
              <h2 id="about-heading">About the Department</h2>
              <p>Building resilient software engineers and cloud architects since 2004.</p>
            </div>

            <div className="card-grid">
              <article className="card">
                <span className="tag">Vision</span>
                <h3>Academic & Research Excellence</h3>
                <p className="card-muted">
                  To be a nationally recognized center of excellence in Information Technology
                  education, cloud-native engineering, and ethical computing.
                </p>
              </article>
              <article className="card">
                <span className="tag">Mission</span>
                <h3>Industry-Ready Graduates</h3>
                <p className="card-muted">
                  Equip students with strong fundamentals in algorithms, distributed systems,
                  DevOps automation, and cybersecurity through hands-on project-based learning.
                </p>
              </article>
              <article className="card">
                <span className="tag">Programs</span>
                <h3>B.Tech & M.Tech in IT</h3>
                <p className="card-muted">
                  Annual intake of 120 B.Tech students and 18 M.Tech students, supported by 22
                  experienced faculty members and 6 specialized laboratories.
                </p>
              </article>
            </div>
          </section>
        )}

        {activeTab === 'faculty' && (
          <section aria-labelledby="faculty-heading">
            <div className="section-header">
              <h2 id="faculty-heading">Faculty Directory</h2>
              <p>Experienced researchers and mentors guiding the IT Department.</p>
            </div>

            <div className="card-grid">
              {FACULTY_LIST.map((member) => (
                <article className="card" key={member.id}>
                  <span className="tag">{member.experience}</span>
                  <h3>{member.name}</h3>
                  <div className="card-meta">{member.role}</div>
                  <p className="card-muted">{member.qualification}</p>
                  <p className="card-muted">
                    <strong>Focus:</strong> {member.specialization}
                  </p>
                  <p className="card-muted">{member.email}</p>
                </article>
              ))}
            </div>
          </section>
        )}

        {activeTab === 'notices' && (
          <section aria-labelledby="notices-heading">
            <div className="section-header">
              <h2 id="notices-heading">Official Notices</h2>
              <p>Latest academic, examination, and placement announcements.</p>
            </div>

            <div className="card-grid">
              {NOTICES.map((notice) => (
                <article className="card" key={notice.id}>
                  <span className={`tag ${notice.urgent ? 'tag-urgent' : ''}`}>
                    {notice.urgent ? 'Urgent • ' : ''}
                    {notice.category}
                  </span>
                  <div className="card-meta">{notice.date}</div>
                  <h3>{notice.title}</h3>
                  <p className="card-muted">{notice.summary}</p>
                </article>
              ))}
            </div>
          </section>
        )}

        {activeTab === 'events' && (
          <section aria-labelledby="events-heading">
            <div className="section-header">
              <h2 id="events-heading">Department Events</h2>
              <p>Upcoming technical showcases, hackathons, and workshops.</p>
            </div>

            <div className="card-grid">
              {EVENTS.map((evt) => (
                <article className="card" key={evt.id}>
                  <span className="tag">{evt.tag}</span>
                  <div className="card-meta">
                    {evt.date} • {evt.venue}
                  </div>
                  <h3>{evt.title}</h3>
                  <p className="card-muted">{evt.description}</p>
                </article>
              ))}
            </div>
          </section>
        )}

        {activeTab === 'placements' && (
          <section aria-labelledby="placements-heading">
            <div className="section-header">
              <h2 id="placements-heading">Placements ({PLACEMENT_STATS.academicYear})</h2>
              <p>Consistent placement outcomes across cloud, SRE, and product engineering roles.</p>
            </div>

            <div className="stats-grid">
              <div className="stat-card">
                <div className="stat-value">
                  {PLACEMENT_STATS.studentsPlaced} / {PLACEMENT_STATS.eligibleStudents}
                </div>
                <div className="stat-label">Students Placed</div>
              </div>
              <div className="stat-card">
                <div className="stat-value">{PLACEMENT_STATS.highestCtc}</div>
                <div className="stat-label">Highest Package</div>
              </div>
              <div className="stat-card">
                <div className="stat-value">{PLACEMENT_STATS.averageCtc}</div>
                <div className="stat-label">Average Package</div>
              </div>
              <div className="stat-card">
                <div className="stat-value">{PLACEMENT_STATS.medianCtc}</div>
                <div className="stat-label">Median Package</div>
              </div>
            </div>

            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Recruiter</th>
                    <th>Role</th>
                    <th>Package</th>
                    <th>Offers</th>
                  </tr>
                </thead>
                <tbody>
                  {PLACEMENT_STATS.recentOffers.map((offer) => (
                    <tr key={`${offer.company}-${offer.role}`}>
                      <td>{offer.company}</td>
                      <td>{offer.role}</td>
                      <td>{offer.package}</td>
                      <td>{offer.count}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </section>
        )}

        {activeTab === 'contact' && (
          <section aria-labelledby="contact-heading">
            <div className="section-header">
              <h2 id="contact-heading">Contact the Department</h2>
              <p>Reach out to the IT Department office for academic or placement inquiries.</p>
            </div>

            <div className="contact-layout">
              <div className="card">
                <h3>Department Office</h3>
                <p className="card-muted">
                  <strong>Address:</strong> {DEPARTMENT_INFO.location}
                </p>
                <p className="card-muted">
                  <strong>Email:</strong> {DEPARTMENT_INFO.email}
                </p>
                <p className="card-muted">
                  <strong>Phone:</strong> {DEPARTMENT_INFO.phone}
                </p>
                <p className="card-muted">
                  <strong>Hours:</strong> {DEPARTMENT_INFO.officeHours}
                </p>
              </div>

              <form className="card" onSubmit={handleContactSubmit}>
                <h3>Send an Inquiry</h3>
                <div className="form-group">
                  <label htmlFor="contact-name">Full Name</label>
                  <input
                    id="contact-name"
                    type="text"
                    required
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    placeholder="Enter your name"
                  />
                </div>
                <div className="form-group">
                  <label htmlFor="contact-email">Email Address</label>
                  <input
                    id="contact-email"
                    type="email"
                    required
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    placeholder="you@example.edu.in"
                  />
                </div>
                <div className="form-group">
                  <label htmlFor="contact-message">Message</label>
                  <textarea
                    id="contact-message"
                    rows="3"
                    required
                    value={formData.message}
                    onChange={(e) => setFormData({ ...formData, message: e.target.value })}
                    placeholder="Write your query..."
                  />
                </div>
                <button type="submit" className="btn-submit">
                  Submit Inquiry
                </button>
                {contactSubmitted && (
                  <div className="alert-success" role="alert">
                    Thank you! Your inquiry has been recorded for the IT Department office.
                  </div>
                )}
              </form>
            </div>
          </section>
        )}
      </main>

      {/* Footer */}
      <footer className="footer">
        <div className="footer-inner">
          <span>
            © 2026 {DEPARTMENT_INFO.departmentName}, {DEPARTMENT_INFO.collegeName}
          </span>
          <span>
            CloudForge Next • UC11 Static CI/CD • v{appVersion} ({deployEnv})
          </span>
        </div>
      </footer>
    </div>
  );
}
