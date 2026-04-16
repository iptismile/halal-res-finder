import { Heart } from 'lucide-react';
import { useStore } from '../store/useStore';
import { RESTAURANTS } from '../data/restaurants';
import RestaurantCard from '../components/RestaurantCard';
import styles from './FavoritesPage.module.css';

export default function FavoritesPage() {
  const { favorites, setActiveTab } = useStore();
  const favRestaurants = RESTAURANTS.filter((r) => favorites.includes(r.id));

  if (favRestaurants.length === 0) {
    return (
      <div className={styles.empty}>
        <div className={styles.emptyIcon}><Heart size={64} color="var(--text-hint)" /></div>
        <h2 className={styles.emptyTitle}>No favorites yet</h2>
        <p className={styles.emptySub}>Save restaurants to access them offline — perfect for areas with weak internet.</p>
        <button className={styles.exploreBtn} onClick={() => setActiveTab('home')}>
          Explore Restaurants
        </button>
      </div>
    );
  }

  return (
    <div className={styles.page}>
      <div className={styles.header}>
        <h1 className={styles.title}>My Favorites</h1>
        <div className={styles.offlineBadge}>
          📶 {favRestaurants.length} saved offline
        </div>
      </div>
      <div className={styles.list}>
        {favRestaurants.map((r) => (
          <RestaurantCard key={r.id} restaurant={r} variant="list" />
        ))}
      </div>
    </div>
  );
}
