import { useState } from 'react';
import { X, CheckCircle } from 'lucide-react';
import { useStore } from '../store/useStore';
import { CITIES, CATEGORIES } from '../data/restaurants';
import styles from './SubmitRestaurantModal.module.css';

export default function SubmitRestaurantModal() {
  const { setShowSubmitForm } = useStore();
  const [submitted, setSubmitted] = useState(false);
  const [form, setForm] = useState({
    name: '', address: '', phone: '', city: 'dire_dawa',
    category: 'Restaurant', description: '',
    hasPrayerSpace: false, isFamilyFriendly: false,
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setSubmitted(true);
  };

  if (submitted) {
    return (
      <div className={styles.overlay} onClick={() => setShowSubmitForm(false)}>
        <div className={styles.modal} onClick={(e) => e.stopPropagation()}>
          <div className={styles.success}>
            <CheckCircle size={64} color="var(--halal-green)" />
            <h2>Submitted Successfully!</h2>
            <p>Thank you for contributing to the halal community. Our team will review your submission within 24-48 hours.</p>
            <button className={styles.doneBtn} onClick={() => setShowSubmitForm(false)}>Done</button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className={styles.overlay} onClick={() => setShowSubmitForm(false)}>
      <div className={styles.modal} onClick={(e) => e.stopPropagation()}>
        <div className={styles.header}>
          <h2 className={styles.title}>Submit a Restaurant</h2>
          <button className={styles.closeBtn} onClick={() => setShowSubmitForm(false)}>
            <X size={18} />
          </button>
        </div>

        <form className={styles.form} onSubmit={handleSubmit}>
          <div className={styles.field}>
            <label>Restaurant Name *</label>
            <input
              type="text" placeholder="e.g. Al-Nour Restaurant"
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
              required
            />
          </div>

          <div className={styles.row}>
            <div className={styles.field}>
              <label>City *</label>
              <select value={form.city} onChange={(e) => setForm({ ...form, city: e.target.value })}>
                {CITIES.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
              </select>
            </div>
            <div className={styles.field}>
              <label>Category *</label>
              <select value={form.category} onChange={(e) => setForm({ ...form, category: e.target.value })}>
                {CATEGORIES.map((c) => <option key={c} value={c}>{c}</option>)}
              </select>
            </div>
          </div>

          <div className={styles.field}>
            <label>Address *</label>
            <input
              type="text" placeholder="Street, District"
              value={form.address}
              onChange={(e) => setForm({ ...form, address: e.target.value })}
              required
            />
          </div>

          <div className={styles.field}>
            <label>Phone Number</label>
            <input
              type="tel" placeholder="+251..."
              value={form.phone}
              onChange={(e) => setForm({ ...form, phone: e.target.value })}
            />
          </div>

          <div className={styles.field}>
            <label>Description</label>
            <textarea
              rows={3}
              placeholder="Describe the restaurant, halal certification, specialties..."
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
            />
          </div>

          <div className={styles.checkboxRow}>
            <label className={styles.checkbox}>
              <input
                type="checkbox"
                checked={form.hasPrayerSpace}
                onChange={(e) => setForm({ ...form, hasPrayerSpace: e.target.checked })}
              />
              🕌 Prayer Space Available
            </label>
            <label className={styles.checkbox}>
              <input
                type="checkbox"
                checked={form.isFamilyFriendly}
                onChange={(e) => setForm({ ...form, isFamilyFriendly: e.target.checked })}
              />
              👨‍👩‍👧 Family Friendly
            </label>
          </div>

          <button type="submit" className={styles.submitBtn}>
            Submit for Review
          </button>
          <p className={styles.note}>
            Your submission will be reviewed by our team before being published.
          </p>
        </form>
      </div>
    </div>
  );
}
