import { useEffect, useState } from 'react';
import { MapContainer, TileLayer, Marker, Popup, useMap } from 'react-leaflet';
import L from 'leaflet';
import { useStore } from '../store/useStore';
import { CITIES } from '../data/restaurants';
import HalalBadge from '../components/HalalBadge';
import StarRating from '../components/StarRating';
import styles from './MapPage.module.css';

// Fix Leaflet default icon
delete (L.Icon.Default.prototype as any)._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
  iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
});

const createIcon = (status: string) => {
  const color = status === 'adminVerified' ? '#16A34A' : status === 'communityTrusted' ? '#0284C7' : '#D97706';
  return L.divIcon({
    html: `<div style="
      width:32px;height:32px;border-radius:50% 50% 50% 0;
      background:${color};border:3px solid white;
      box-shadow:0 2px 8px rgba(0,0,0,0.3);
      transform:rotate(-45deg);
      display:flex;align-items:center;justify-content:center;
    "><span style="transform:rotate(45deg);font-size:14px;">🍽️</span></div>`,
    className: '',
    iconSize: [32, 32],
    iconAnchor: [16, 32],
    popupAnchor: [0, -36],
  });
};

function MapController({ city }: { city: string }) {
  const map = useMap();
  useEffect(() => {
    const c = CITIES.find((x) => x.id === city) || CITIES[0];
    map.flyTo([c.lat, c.lng], c.zoom, { duration: 1.2 });
  }, [city, map]);
  return null;
}

export default function MapPage() {
  const { filteredRestaurants, setSelectedRestaurant } = useStore();
  const [selectedCity, setSelectedCity] = useState('dire_dawa');
  const defaultCity = CITIES[0];

  return (
    <div className={styles.page}>
      {/* City switcher */}
      <div className={styles.cityBar}>
        {CITIES.map((c) => (
          <button
            key={c.id}
            className={`${styles.cityBtn} ${selectedCity === c.id ? styles.cityActive : ''}`}
            onClick={() => setSelectedCity(c.id)}
          >
            {c.emoji} {c.name}
          </button>
        ))}
      </div>

      {/* Map */}
      <div className={styles.mapWrap}>
        <MapContainer
          center={[defaultCity.lat, defaultCity.lng]}
          zoom={defaultCity.zoom}
          style={{ width: '100%', height: '100%' }}
          zoomControl={false}
        >
          <TileLayer
            url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            attribution='&copy; <a href="https://openstreetmap.org">OpenStreetMap</a>'
          />
          <MapController city={selectedCity} />
          {filteredRestaurants.map((r) => (
            <Marker
              key={r.id}
              position={[r.latitude, r.longitude]}
              icon={createIcon(r.halalStatus)}
              eventHandlers={{ click: () => setSelectedRestaurant(r) }}
            >
              <Popup>
                <div style={{ fontFamily: 'Cairo', minWidth: 180 }}>
                  <div style={{ fontWeight: 700, fontSize: 14, marginBottom: 4 }}>{r.name}</div>
                  <HalalBadge status={r.halalStatus} small />
                  <div style={{ marginTop: 6 }}>
                    <StarRating rating={r.rating} reviewCount={r.reviewCount} size={12} />
                  </div>
                  <div style={{ fontSize: 12, color: 'var(--text-hint)', marginTop: 4 }}>{r.address}</div>
                  <button
                    onClick={() => setSelectedRestaurant(r)}
                    style={{
                      marginTop: 8, width: '100%', padding: '6px',
                      background: 'var(--primary)', color: 'white',
                      border: 'none', borderRadius: 6, fontSize: 12, fontWeight: 700,
                      cursor: 'pointer', fontFamily: 'Cairo',
                    }}
                  >
                    View Details
                  </button>
                </div>
              </Popup>
            </Marker>
          ))}
        </MapContainer>

        {/* Legend */}
        <div className={styles.legend}>
          <div className={styles.legendItem}><span className={styles.dot} style={{ background: '#16A34A' }} /> Admin Verified</div>
          <div className={styles.legendItem}><span className={styles.dot} style={{ background: '#0284C7' }} /> Community Trusted</div>
          <div className={styles.legendItem}><span className={styles.dot} style={{ background: '#D97706' }} /> Unverified</div>
        </div>

        {/* Count */}
        <div className={styles.countBadge}>
          {filteredRestaurants.length} halal places
        </div>
      </div>
    </div>
  );
}
