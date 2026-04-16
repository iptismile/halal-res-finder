import { Heart, MapPin } from 'lucide-react';
import type { Restaurant } from '../types';
import { useStore } from '../store/useStore';
import HalalBadge from './HalalBadge';
import StarRating from './StarRating';
import styles from './RestaurantCard.module.css';

const PRICE_SYMBOLS = { budget: '₿', moderate: '₿₿', upscale: '₿₿₿' };

interface Props {
  restaurant: Restaurant;
  variant?: 'card' | 'list';
}

export default function RestaurantCard({ restaurant: r, variant = 'card' }: Props) {
  const { toggleFavorite, isFavorite, setSelectedRestaurant } = useStore();
  const fav = isFavorite(r.id);

  if (variant === 'list') {
    return (
      <div className={styles.listItem} onClick={() => setSelectedRestaurant(r)}>
        <div className={styles.listThumb}>
          {r.photoUrls[0]
            ? <img src={r.photoUrls[0]} alt={r.name} />
            : <div className={styles.thumbPlaceholder}>🍽️</div>
          }
          {r.isSponsored && <span className={styles.sponsoredBadge}>Ad</span>}
        </div>
        <div className={styles.listInfo}>
          <div className={styles.listTop}>
            <span className={styles.listName}>{r.name}</span>
            <HalalBadge status={r.halalStatus} small />
          </div>
          <div className={styles.listMeta}>
            <span className={styles.category}>{r.category}</span>
            <span className={styles.price}>{PRICE_SYMBOLS[r.priceLevel]}</span>
          </div>
          <StarRating rating={r.rating} reviewCount={r.reviewCount} size={13} />
          <div className={styles.listBottom}>
            <span className={styles.address}><MapPin size={11} /> {r.address}</span>
            <span className={`${styles.openBadge} ${r.isOpen ? styles.open : styles.closed}`}>
              {r.isOpen ? '● Open' : '● Closed'}
            </span>
          </div>
        </div>
        <button
          className={`${styles.favBtn} ${fav ? styles.favActive : ''}`}
          onClick={(e) => { e.stopPropagation(); toggleFavorite(r.id); }}
        >
          <Heart size={16} fill={fav ? 'currentColor' : 'none'} />
        </button>
      </div>
    );
  }

  return (
    <div className={styles.card} onClick={() => setSelectedRestaurant(r)}>
      <div className={styles.cardImg}>
        {r.photoUrls[0]
          ? <img src={r.photoUrls[0]} alt={r.name} />
          : <div className={styles.imgPlaceholder}>🍽️</div>
        }
        <div className={styles.cardImgOverlay} />
        {r.isSponsored && <span className={styles.sponsoredBadge}>Sponsored</span>}
        <button
          className={`${styles.favBtn} ${fav ? styles.favActive : ''}`}
          onClick={(e) => { e.stopPropagation(); toggleFavorite(r.id); }}
        >
          <Heart size={16} fill={fav ? 'currentColor' : 'none'} />
        </button>
        <div className={styles.cardBottom}>
          <HalalBadge status={r.halalStatus} small />
          <span className={`${styles.openBadge} ${r.isOpen ? styles.open : styles.closed}`}>
            {r.isOpen ? '● Open' : '● Closed'}
          </span>
        </div>
      </div>
      <div className={styles.cardBody}>
        <div className={styles.cardName}>{r.name}</div>
        <div className={styles.cardMeta}>
          <span className={styles.category}>{r.category}</span>
          <span className={styles.price}>{PRICE_SYMBOLS[r.priceLevel]}</span>
        </div>
        <StarRating rating={r.rating} reviewCount={r.reviewCount} size={13} />
        <div className={styles.cardAddress}>
          <MapPin size={11} /> {r.address}
        </div>
        {r.hasPrayerSpace && (
          <div className={styles.feature}>🕌 Prayer Space</div>
        )}
      </div>
    </div>
  );
}
