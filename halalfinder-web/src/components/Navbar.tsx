import { Search, Bell } from 'lucide-react';
import { useStore } from '../store/useStore';
import styles from './Navbar.module.css';

export default function Navbar() {
  const { searchQuery, setSearchQuery, setShowAuthModal, isLoggedIn, userName, setActiveTab } = useStore();

  return (
    <header className={styles.navbar}>
      <div className={styles.inner}>
        {/* Logo */}
        <div className={styles.logo} onClick={() => setActiveTab('home')}>
          <div className={styles.logoIcon}>🕌</div>
          <div>
            <div className={styles.logoText}>HalalFinder</div>
            <div className={styles.logoSub}>بِسْمِ اللَّهِ</div>
          </div>
        </div>

        {/* Search */}
        <div className={styles.searchWrap}>
          <Search size={16} color="var(--text-hint)" />
          <input
            className={styles.searchInput}
            placeholder="Search halal restaurants, food..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>

        {/* Actions */}
        <div className={styles.actions}>
          <button className={styles.iconBtn} title="Notifications">
            <Bell size={20} />
          </button>
          {isLoggedIn ? (
            <div className={styles.avatar} onClick={() => setActiveTab('profile')}>
              {userName[0]?.toUpperCase() || 'U'}
            </div>
          ) : (
            <button className={styles.loginBtn} onClick={() => setShowAuthModal(true)}>
              Login
            </button>
          )}
        </div>
      </div>
    </header>
  );
}
