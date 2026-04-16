import { X } from 'lucide-react';
import { useStore } from '../store/useStore';
import { CATEGORIES } from '../data/restaurants';
import styles from './FilterDrawer.module.css';

export default function FilterDrawer() {
  const { filters, setFilters, resetFilters, setShowFilters } = useStore();

  return (
    <div className={styles.overlay} onClick={() => setShowFilters(false)}>
      <div className={styles.drawer} onClick={(e) => e.stopPropagation()}>
        <div className={styles.header}>
          <h2 className={styles.title}>Filters</h2>
          <div style={{ display: 'flex', gap: 8 }}>
            <button className={styles.clearBtn} onClick={() => { resetFilters(); setShowFilters(false); }}>
              Clear All
            </button>
            <button className={styles.closeBtn} onClick={() => setShowFilters(false)}>
              <X size={18} />
            </button>
          </div>
        </div>

        <div className={styles.body}>
          {/* Category */}
          <div className={styles.section}>
            <div className={styles.sectionTitle}>Category</div>
            <div className={styles.chipGrid}>
              <button
                className={`${styles.chip} ${!filters.category ? styles.chipActive : ''}`}
                onClick={() => setFilters({ category: null })}
              >All</button>
              {CATEGORIES.map((c) => (
                <button
                  key={c}
                  className={`${styles.chip} ${filters.category === c ? styles.chipActive : ''}`}
                  onClick={() => setFilters({ category: c })}
                >{c}</button>
              ))}
            </div>
          </div>

          {/* Features */}
          <div className={styles.section}>
            <div className={styles.sectionTitle}>Features</div>
            <div className={styles.toggleList}>
              <label className={styles.toggle}>
                <input
                  type="checkbox"
                  checked={filters.hasPrayerSpace}
                  onChange={(e) => setFilters({ hasPrayerSpace: e.target.checked })}
                />
                <span>🕌 Prayer Space Available</span>
              </label>
              <label className={styles.toggle}>
                <input
                  type="checkbox"
                  checked={filters.isFamilyFriendly}
                  onChange={(e) => setFilters({ isFamilyFriendly: e.target.checked })}
                />
                <span>👨‍👩‍👧 Family Friendly</span>
              </label>
              <label className={styles.toggle}>
                <input
                  type="checkbox"
                  checked={filters.adminVerifiedOnly}
                  onChange={(e) => setFilters({ adminVerifiedOnly: e.target.checked })}
                />
                <span>✅ Admin Verified Only</span>
              </label>
            </div>
          </div>

          {/* Price */}
          <div className={styles.section}>
            <div className={styles.sectionTitle}>Price Level</div>
            <div className={styles.priceRow}>
              {(['budget', 'moderate', 'upscale'] as const).map((p) => (
                <button
                  key={p}
                  className={`${styles.priceBtn} ${filters.priceLevel === p ? styles.priceActive : ''}`}
                  onClick={() => setFilters({ priceLevel: filters.priceLevel === p ? null : p })}
                >
                  {p === 'budget' ? '₿ Budget' : p === 'moderate' ? '₿₿ Moderate' : '₿₿₿ Upscale'}
                </button>
              ))}
            </div>
          </div>
        </div>

        <div className={styles.footer}>
          <button className={styles.applyBtn} onClick={() => setShowFilters(false)}>
            Apply Filters
          </button>
        </div>
      </div>
    </div>
  );
}
