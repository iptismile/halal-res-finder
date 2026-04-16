import { X, MapPin, Phone, Navigation, Heart, Share2, Flag } from 'lucide-react';
import { useStore } from '../store/useStore';
import HalalBadge from './HalalBadge';
import StarRating from './StarRating';
import styles from './RestaurantModal.module.css';

const PRICE_SYMBOLS = { budget: '₿ Budget', moderate: '₿₿ Moderate', upscale: '₿₿₿ Upscale' };

export default function RestaurantModal() {
  const { selectedRestaurant: r, setSelectedRestaurant, toggleFavorite, isFavorite } = useStore();
  if (!r) return null;

  const fav = isFavorite(r.id);

  const openDirections = () => {
    window.open(`https://www.google.com/maps/dir/?api=1&destination=${r.latitude},${r.longitude}`, '_blank');
  };

  return (
    <div className={styles.overlay} onClick={() => setSelectedRestaurant(null)}>
      <div className={styles.modal} onClick={(e) => e.stopPropagation()}>
        {/* Image */}
        <div className={styles.imgWrap}>
          {r.photoUrls[0]
            ? <img src={r.photoUrls[0]} alt={r.name} className={styles.img} />
            : <div className={styles.imgPlaceholder}>🍽️</div>
          }
          <div className={styles.imgOverlay} />
          <button className={styles.closeBtn} onClick={() => setSelectedRestaurant(null)}>
            <X size={18} />
          </button>
          <button
            className={`${styles.favBtn} ${fav ? styles.favActive : ''}`}
            onClick={() => toggleFavorite(r.id)}
          >
            <Heart size={18} fill={fav ? 'currentColor' : 'none'} />
          </button>
          {r.isSponsored && <span className={styles.sponsoredBadge}>Sponsored</span>}
        </div>

        <div className={styles.body}>
          {/* Header */}
          <div className={styles.header}>
            <div>
              <h2 className={styles.name}>{r.name}</h2>
              <div className={styles.meta}>
                <span className={styles.category}>{r.category}</span>
                <span className={styles.price}>{PRICE_SYMBOLS[r.priceLevel]}</span>
                <span className={`${styles.openBadge} ${r.isOpen ? styles.open : styles.closed}`}>
                  {r.isOpen ? '● Open Now' : '● Closed'}
                </span>
              </div>
            </div>
            <HalalBadge status={r.halalStatus} />
          </div>

          {/* Rating */}
          <StarRating rating={r.rating} reviewCount={r.reviewCount} size={16} />

          {/* Halal Confidence */}
          <div className={styles.confidenceWrap}>
            <div className={styles.confidenceHeader}>
              <span>🛡️ Halal Trust Score</span>
              <strong style={{ color: r.halalConfidenceScore >= 80 ? 'var(--halal-green)' : 'var(--warning)' }}>
                {r.halalConfidenceScore}%
              </strong>
            </div>
            <div className={styles.progressBg}>
              <div
                className={styles.progressFill}
                style={{
                  width: `${r.halalConfidenceScore}%`,
                  background: r.halalConfidenceScore >= 80 ? 'var(--halal-green)' : 'var(--warning)',
                }}
              />
            </div>
          </div>

          {/* Features */}
          <div className={styles.features}>
            {r.hasPrayerSpace && <span className={styles.feature}>🕌 Prayer Space</span>}
            {r.isFamilyFriendly && <span className={styles.feature}>👨‍👩‍👧 Family Friendly</span>}
            {r.tags.slice(0, 3).map((t) => (
              <span key={t} className={styles.tag}>#{t}</span>
            ))}
          </div>

          {/* Info */}
          <div className={styles.infoList}>
            <div className={styles.infoRow}>
              <MapPin size={15} color="var(--error)" />
              <span>{r.address}</span>
            </div>
            {r.phoneNumber && (
              <div className={styles.infoRow}>
                <Phone size={15} color="var(--success)" />
                <a href={`tel:${r.phoneNumber}`} style={{ color: 'var(--primary)' }}>{r.phoneNumber}</a>
              </div>
            )}
          </div>

          {/* Description */}
          <p className={styles.desc}>{r.description}</p>

          {/* Actions */}
          <div className={styles.actions}>
            <button className={styles.primaryBtn} onClick={openDirections}>
              <Navigation size={16} /> Directions
            </button>
            <button className={`${styles.secondaryBtn} ${fav ? styles.favActive2 : ''}`} onClick={() => toggleFavorite(r.id)}>
              <Heart size={16} fill={fav ? 'currentColor' : 'none'} />
              {fav ? 'Saved' : 'Save'}
            </button>
            <button className={styles.iconBtn2}>
              <Share2 size={16} />
            </button>
            <button className={styles.iconBtn2}>
              <Flag size={16} />
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
