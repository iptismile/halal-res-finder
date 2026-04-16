import { useStore } from './store/useStore';
import Navbar from './components/Navbar';
import BottomNav from './components/BottomNav';
import HomePage from './pages/HomePage';
import MapPage from './pages/MapPage';
import FavoritesPage from './pages/FavoritesPage';
import ProfilePage from './pages/ProfilePage';
import SharePage from './pages/SharePage';
import RestaurantModal from './components/RestaurantModal';
import SubmitRestaurantModal from './components/SubmitRestaurantModal';
import AuthModal from './components/AuthModal';
import FilterDrawer from './components/FilterDrawer';

export default function App() {
  const { activeTab, selectedRestaurant, showSubmitForm, showAuthModal, showFilters } = useStore();

  return (
    <div style={{ minHeight: '100vh', background: 'var(--bg)', display: 'flex', flexDirection: 'column' }}>
      <Navbar />

      <main style={{ flex: 1, paddingBottom: '72px' }}>
        {activeTab === 'home' && <HomePage />}
        {activeTab === 'map' && <MapPage />}
        {activeTab === 'favorites' && <FavoritesPage />}
        {activeTab === 'share' && <SharePage />}
        {activeTab === 'profile' && <ProfilePage />}
      </main>

      <BottomNav />

      {/* Modals */}
      {selectedRestaurant && <RestaurantModal />}
      {showSubmitForm && <SubmitRestaurantModal />}
      {showAuthModal && <AuthModal />}
      {showFilters && <FilterDrawer />}
    </div>
  );
}
