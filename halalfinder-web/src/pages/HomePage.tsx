import { SlidersHorizontal, Plus, Star, Sparkles } from 'lucide-react';
import { useStore } from '../store/useStore';
import { CITIES, CATEGORIES } from '../data/restaurants';
import RestaurantCard from '../components/RestaurantCard';
import styles from './HomePage.module.css';

export default function HomePage() {
  const { filteredRestaurants, filters, setFilters, setShowFilters, setShowSubmitForm } = useStore();

  const featured = filteredRestaurants.filter((r) => r.isFeatured);
  const topRated = [...filteredRestaurants].sort((a, b) => b.rating - a.rating).slice(0, 6);

  return (
    <div className={styles.page}>
      {/* Hero Banner */}
      <div className={styles.hero}>
        <div className={styles.heroContent}>
          <div className={styles.heroArabic}>بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ</div>
          <h1 className={styles.heroTitle}>Find Trusted Halal Food</h1>
          <p className={styles.heroSub}>Verified restaurants in Dire Dawa, Addis Ababa & Harar</p>
          <div className={styles.heroStats}>
            <div className={styles.stat}><strong>{filteredRestaurants.length}</strong> Restaurants</div>
            <div className={styles.statDivider} />
            <div className={styles.stat}><strong>3</strong> Cities</div>
            <div className={styles.statDivider} />
            <div className={styles.stat}><strong>100%</strong> Halal</div>
          </div>
        </div>
        <div className={styles.heroEmoji}>🕌</div>
      </div>

      <div className={styles.content}>
        {/* City Selector */}
        <div className={styles.cityRow}>
          <button
            className={`${styles.cityChip} ${filters.city === 'all' ? styles.cityActive : ''}`}
            onClick={() => setFilters({ city: 'all' })}
          >
            🇪🇹 All Cities
          </button>
          {CITIES.map((c) => (
            <button
              key={c.id}
              className={`${styles.cityChip} ${filters.city === c.id ? styles.cityActive : ''}`}
              onClick={() => setFilters({ city: c.id })}
            >
              {c.emoji} {c.name}
            </button>
          ))}
        </div>

        {/* Category Chips */}
        <div className={styles.catRow}>
          <button
            className={`${styles.catChip} ${!filters.category ? styles.catActive : ''}`}
            onClick={() => setFilters({ category: null })}
          >All</button>
          {CATEGORIES.map((cat) => (
            <button
              key={cat}
              className={`${styles.catChip} ${filters.category === cat ? styles.catActive : ''}`}
              onClick={() => setFilters({ category: cat })}
            >
              {cat}
            </button>
          ))}
        </div>

        {/* Filter + Submit row */}
        <div className={styles.actionRow}>
          <button className={styles.filterBtn} onClick={() => setShowFilters(true)}>
            <SlidersHorizontal size={16} /> Filters
          </button>
          <button className={styles.submitBtn} onClick={() => setShowSubmitForm(true)}>
            <Plus size={16} /> Submit Restaurant
          </button>
        </div>

        {/* Featured */}
        {featured.length > 0 && (
          <section className={styles.section}>
            <div className={styles.sectionHeader}>
              <div className={styles.sectionTitle}><Sparkles size={18} color="var(--gold)" /> Featured</div>
            </div>
            <div className={styles.hScroll}>
              {featured.map((r) => <RestaurantCard key={r.id} restaurant={r} variant="card" />)}
            </div>
          </section>
        )}

        {/* Top Rated */}
        <section className={styles.section}>
          <div className={styles.sectionHeader}>
            <div className={styles.sectionTitle}><Star size={18} color="var(--gold)" /> Top Rated</div>
            <span className={styles.count}>{topRated.length} places</span>
          </div>
          <div className={styles.listStack}>
            {topRated.map((r) => <RestaurantCard key={r.id} restaurant={r} variant="list" />)}
          </div>
        </section>

        {/* All Results */}
        {filteredRestaurants.length === 0 && (
          <div className={styles.empty}>
            <div className={styles.emptyIcon}>🔍</div>
            <div className={styles.emptyTitle}>No restaurants found</div>
            <div className={styles.emptySub}>Try adjusting your filters or search query</div>
          </div>
        )}
      </div>

      {/* FAB */}
      <button className={styles.fab} onClick={() => setShowSubmitForm(true)}>
        <Plus size={22} />
      </button>
    </div>
  );
}
