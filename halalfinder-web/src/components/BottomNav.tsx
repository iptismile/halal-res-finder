import { Home, Map, Heart, Share2, User } from 'lucide-react';
import { useStore } from '../store/useStore';
import styles from './BottomNav.module.css';

const tabs = [
  { id: 'home' as const, label: 'Home', icon: Home },
  { id: 'map' as const, label: 'Map', icon: Map },
  { id: 'favorites' as const, label: 'Favorites', icon: Heart },
  { id: 'share' as const, label: 'Share', icon: Share2 },
  { id: 'profile' as const, label: 'Profile', icon: User },
];

export default function BottomNav() {
  const { activeTab, setActiveTab, favorites } = useStore();

  return (
    <nav className={styles.nav}>
      {tabs.map(({ id, label, icon: Icon }) => (
        <button
          key={id}
          className={`${styles.tab} ${activeTab === id ? styles.active : ''}`}
          onClick={() => setActiveTab(id)}
        >
          <div className={styles.iconWrap}>
            <Icon size={22} />
            {id === 'favorites' && favorites.length > 0 && (
              <span className={styles.badge}>{favorites.length}</span>
            )}
          </div>
          <span className={styles.label}>{label}</span>
        </button>
      ))}
    </nav>
  );
}
