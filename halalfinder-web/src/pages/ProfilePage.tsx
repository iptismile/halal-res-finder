import { Heart, Plus, Globe, Info, LogOut, ChevronRight, Shield } from 'lucide-react';
import { useStore } from '../store/useStore';
import styles from './ProfilePage.module.css';

export default function ProfilePage() {
  const { isLoggedIn, userName, logout, favorites, setActiveTab, setShowSubmitForm, setShowAuthModal } = useStore();

  const menuItems = [
    { icon: Heart, label: 'My Favorites', sub: `${favorites.length} saved restaurants`, action: () => setActiveTab('favorites') },
    { icon: Plus, label: 'Submit a Restaurant', sub: 'Help grow the halal community', action: () => setShowSubmitForm(true) },
    { icon: Shield, label: 'Halal Verification', sub: 'Learn how we verify restaurants', action: () => {} },
    { icon: Globe, label: 'Language', sub: 'English / አማርኛ / Afaan Oromo', action: () => {} },
    { icon: Info, label: 'About HalalFinder', sub: 'Version 1.0.0 • Made for Ethiopia 🇪🇹', action: () => {} },
  ];

  return (
    <div className={styles.page}>
      {/* Profile Header */}
      <div className={styles.header}>
        <div className={styles.avatar}>
          {isLoggedIn ? userName[0]?.toUpperCase() : '👤'}
        </div>
        <div className={styles.info}>
          <div className={styles.name}>{isLoggedIn ? userName : 'Guest User'}</div>
          <div className={styles.sub}>{isLoggedIn ? 'HalalFinder Member' : 'Browse as guest'}</div>
        </div>
        {!isLoggedIn && (
          <button className={styles.loginBtn} onClick={() => setShowAuthModal(true)}>
            Login / Register
          </button>
        )}
      </div>

      {/* Stats */}
      <div className={styles.stats}>
        <div className={styles.statItem}>
          <strong>{favorites.length}</strong>
          <span>Favorites</span>
        </div>
        <div className={styles.statDivider} />
        <div className={styles.statItem}>
          <strong>3</strong>
          <span>Cities</span>
        </div>
        <div className={styles.statDivider} />
        <div className={styles.statItem}>
          <strong>10+</strong>
          <span>Restaurants</span>
        </div>
      </div>

      {/* Menu */}
      <div className={styles.menu}>
        {menuItems.map(({ icon: Icon, label, sub, action }) => (
          <button key={label} className={styles.menuItem} onClick={action}>
            <div className={styles.menuIcon}><Icon size={20} color="var(--primary)" /></div>
            <div className={styles.menuText}>
              <div className={styles.menuLabel}>{label}</div>
              <div className={styles.menuSub}>{sub}</div>
            </div>
            <ChevronRight size={16} color="var(--text-hint)" />
          </button>
        ))}
      </div>

      {/* Language selector */}
      <div className={styles.langSection}>
        <div className={styles.langTitle}>🌍 Select Language</div>
        <div className={styles.langRow}>
          {[
            { flag: '🇬🇧', name: 'English', active: true },
            { flag: '🇪🇹', name: 'አማርኛ', active: false },
            { flag: '🇪🇹', name: 'Afaan Oromo', active: false },
          ].map((l) => (
            <button key={l.name} className={`${styles.langBtn} ${l.active ? styles.langActive : ''}`}>
              {l.flag} {l.name}
            </button>
          ))}
        </div>
      </div>

      {/* Logout */}
      {isLoggedIn && (
        <button className={styles.logoutBtn} onClick={logout}>
          <LogOut size={18} /> Logout
        </button>
      )}

      {/* Footer */}
      <div className={styles.footer}>
        <div className={styles.footerArabic}>بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ</div>
        <div className={styles.footerText}>HalalFinder — Serving the Muslim community in Ethiopia 🇪🇹</div>
      </div>
    </div>
  );
}
