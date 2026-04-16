export type HalalStatus = 'adminVerified' | 'communityTrusted' | 'unverified' | 'reported';
export type PriceLevel = 'budget' | 'moderate' | 'upscale';
export type CityId = 'dire_dawa' | 'addis_ababa' | 'harar';

export interface Restaurant {
  id: string;
  name: string;
  description: string;
  address: string;
  city: CityId;
  category: string;
  latitude: number;
  longitude: number;
  phoneNumber?: string;
  website?: string;
  photoUrls: string[];
  rating: number;
  reviewCount: number;
  halalStatus: HalalStatus;
  halalConfidenceScore: number;
  hasPrayerSpace: boolean;
  isFamilyFriendly: boolean;
  isOpen: boolean;
  priceLevel: PriceLevel;
  isFeatured: boolean;
  isSponsored: boolean;
  tags: string[];
  createdAt: string;
}

export interface Review {
  id: string;
  restaurantId: string;
  userId: string;
  userName: string;
  userPhotoUrl?: string;
  rating: number;
  comment: string;
  createdAt: string;
}

export interface City {
  id: CityId;
  name: string;
  nameAm: string;
  nameOr: string;
  lat: number;
  lng: number;
  zoom: number;
  emoji: string;
}

export interface FilterState {
  city: CityId | 'all';
  category: string | null;
  hasPrayerSpace: boolean;
  isFamilyFriendly: boolean;
  adminVerifiedOnly: boolean;
  priceLevel: PriceLevel | null;
  searchQuery: string;
}
