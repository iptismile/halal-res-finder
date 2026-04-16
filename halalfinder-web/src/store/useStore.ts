import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type { Restaurant, FilterState } from '../types';
import { RESTAURANTS } from '../data/restaurants';

interface AppStore {
  // Restaurants
  restaurants: Restaurant[];
  filteredRestaurants: Restaurant[];

  // Filters
  filters: FilterState;
  setFilters: (filters: Partial<FilterState>) => void;
  applyFilters: () => void;
  resetFilters: () => void;

  // Favorites
  favorites: string[];
  toggleFavorite: (id: string) => void;
  isFavorite: (id: string) => boolean;

  // Selected restaurant
  selectedRestaurant: Restaurant | null;
  setSelectedRestaurant: (r: Restaurant | null) => void;

  // UI
  activeTab: 'home' | 'map' | 'favorites' | 'share' | 'profile';
  setActiveTab: (tab: 'home' | 'map' | 'favorites' | 'share' | 'profile') => void;
  searchQuery: string;
  setSearchQuery: (q: string) => void;
  showFilters: boolean;
  setShowFilters: (v: boolean) => void;
  showSubmitForm: boolean;
  setShowSubmitForm: (v: boolean) => void;
  showAuthModal: boolean;
  setShowAuthModal: (v: boolean) => void;
  isLoggedIn: boolean;
  userName: string;
  login: (name: string) => void;
  logout: () => void;
}

const defaultFilters: FilterState = {
  city: 'all',
  category: null,
  hasPrayerSpace: false,
  isFamilyFriendly: false,
  adminVerifiedOnly: false,
  priceLevel: null,
  searchQuery: '',
};

export const useStore = create<AppStore>()(
  persist(
    (set, get) => ({
      restaurants: RESTAURANTS,
      filteredRestaurants: RESTAURANTS,

      filters: defaultFilters,

      setFilters: (newFilters) => {
        set((s) => ({ filters: { ...s.filters, ...newFilters } }));
        get().applyFilters();
      },

      applyFilters: () => {
        const { filters, restaurants } = get();
        let result = [...restaurants];

        if (filters.city !== 'all') {
          result = result.filter((r) => r.city === filters.city);
        }
        if (filters.category) {
          result = result.filter((r) => r.category === filters.category);
        }
        if (filters.hasPrayerSpace) {
          result = result.filter((r) => r.hasPrayerSpace);
        }
        if (filters.isFamilyFriendly) {
          result = result.filter((r) => r.isFamilyFriendly);
        }
        if (filters.adminVerifiedOnly) {
          result = result.filter((r) => r.halalStatus === 'adminVerified');
        }
        if (filters.priceLevel) {
          result = result.filter((r) => r.priceLevel === filters.priceLevel);
        }
        if (filters.searchQuery) {
          const q = filters.searchQuery.toLowerCase();
          result = result.filter(
            (r) =>
              r.name.toLowerCase().includes(q) ||
              r.category.toLowerCase().includes(q) ||
              r.address.toLowerCase().includes(q) ||
              r.tags.some((t) => t.toLowerCase().includes(q))
          );
        }

        set({ filteredRestaurants: result });
      },

      resetFilters: () => {
        set({ filters: defaultFilters, filteredRestaurants: RESTAURANTS });
      },

      favorites: [],
      toggleFavorite: (id) => {
        set((s) => ({
          favorites: s.favorites.includes(id)
            ? s.favorites.filter((f) => f !== id)
            : [...s.favorites, id],
        }));
      },
      isFavorite: (id) => get().favorites.includes(id),

      selectedRestaurant: null,
      setSelectedRestaurant: (r) => set({ selectedRestaurant: r }),

      activeTab: 'home',
      setActiveTab: (tab) => set({ activeTab: tab }),
      searchQuery: '',
      setSearchQuery: (q) => {
        set({ searchQuery: q });
        get().setFilters({ searchQuery: q });
      },
      showFilters: false,
      setShowFilters: (v) => set({ showFilters: v }),
      showSubmitForm: false,
      setShowSubmitForm: (v) => set({ showSubmitForm: v }),
      showAuthModal: false,
      setShowAuthModal: (v) => set({ showAuthModal: v }),
      isLoggedIn: false,
      userName: '',
      login: (name) => set({ isLoggedIn: true, userName: name, showAuthModal: false }),
      logout: () => set({ isLoggedIn: false, userName: '' }),
    }),
    {
      name: 'halalfinder-storage',
      partialize: (s) => ({ favorites: s.favorites, isLoggedIn: s.isLoggedIn, userName: s.userName }),
    }
  )
);
