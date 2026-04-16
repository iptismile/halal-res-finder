import { useState } from 'react';
import { Copy, Check, QrCode, Link2, Send } from 'lucide-react';
import { useStore } from '../store/useStore';
import { RESTAURANTS } from '../data/restaurants';
import styles from './SharePage.module.css';

const APP_URL = window.location.origin;
const APP_TEXT = 'Find trusted halal restaurants in Dire Dawa, Addis Ababa & Harar 🕌';

export default function SharePage() {
  const { favorites, setActiveTab } = useStore();
  const [copiedId, setCopiedId] = useState<string | null>(null);

  const favRestaurants = RESTAURANTS.filter((r) => favorites.includes(r.id));

  const copy = async (text: string, id: string) => {
    await navigator.clipboard.writeText(text);
    setCopiedId(id);
    setTimeout(() => setCopiedId(null), 2000);
  };

  const shareNative = async (title: string, text: string, url: string) => {
    if (navigator.share) {
      await navigator.share({ title, text, url });
    } else {
      copy(url, 'native');
    }
  };

  const shareLinks = [
    {
      id: 'whatsapp',
      label: 'WhatsApp',
      color: '#25D366',
      icon: '💬',
      url: `https://wa.me/?text=${encodeURIComponent(`${APP_TEXT}\n${APP_URL}`)}`,
    },
    {
      id: 'telegram',
      label: 'Telegram',
      color: '#0088CC',
      icon: '✈️',
      url: `https://t.me/share/url?url=${encodeURIComponent(APP_URL)}&text=${encodeURIComponent(APP_TEXT)}`,
    },
    {
      id: 'twitter',
      label: 'Twitter / X',
      color: '#1DA1F2',
      icon: '🐦',
      url: `https://twitter.com/intent/tweet?text=${encodeURIComponent(APP_TEXT)}&url=${encodeURIComponent(APP_URL)}`,
    },
    {
      id: 'facebook',
      label: 'Facebook',
      color: '#1877F2',
      icon: '📘',
      url: `https://www.facebook.com/sharer/sharer.php?u=${encodeURIComponent(APP_URL)}`,
    },
    {
      id: 'email',
      label: 'Email',
      color: '#EA4335',
      icon: '📧',
      url: `mailto:?subject=HalalFinder Ethiopia&body=${encodeURIComponent(`${APP_TEXT}\n\n${APP_URL}`)}`,
    },
    {
      id: 'sms',
      label: 'SMS',
      color: '#34C759',
      icon: '📱',
      url: `sms:?body=${encodeURIComponent(`${APP_TEXT} ${APP_URL}`)}`,
    },
  ];

  return (
    <div className={styles.page}>
      {/* Header */}
      <div className={styles.hero}>
        <div className={styles.heroIcon}>🕌</div>
        <h1 className={styles.heroTitle}>Share HalalFinder</h1>
        <p className={styles.heroSub}>Help your friends & family find trusted halal food in Ethiopia</p>
      </div>

      <div className={styles.content}>

        {/* App link copy */}
        <div className={styles.card}>
          <div className={styles.cardTitle}><Link2 size={16} /> App Link</div>
          <div className={styles.linkRow}>
            <span className={styles.linkText}>{APP_URL}</span>
            <button
              className={`${styles.copyBtn} ${copiedId === 'link' ? styles.copied : ''}`}
              onClick={() => copy(APP_URL, 'link')}
            >
              {copiedId === 'link' ? <Check size={15} /> : <Copy size={15} />}
              {copiedId === 'link' ? 'Copied!' : 'Copy'}
            </button>
          </div>
        </div>

        {/* Native share button (works great on mobile) */}
        <button
          className={styles.nativeShareBtn}
          onClick={() => shareNative('HalalFinder', APP_TEXT, APP_URL)}
        >
          <Send size={18} />
          Share via Phone Apps
        </button>

        {/* Social platforms */}
        <div className={styles.card}>
          <div className={styles.cardTitle}>Share on Social Media</div>
          <div className={styles.socialGrid}>
            {shareLinks.map((s) => (
              <a
                key={s.id}
                href={s.url}
                target="_blank"
                rel="noopener noreferrer"
                className={styles.socialBtn}
                style={{ '--accent': s.color } as React.CSSProperties}
              >
                <span className={styles.socialIcon}>{s.icon}</span>
                <span className={styles.socialLabel}>{s.label}</span>
              </a>
            ))}
          </div>
        </div>

        {/* QR Code */}
        <div className={styles.card}>
          <div className={styles.cardTitle}><QrCode size={16} /> QR Code</div>
          <p className={styles.cardSub}>Let someone scan this to open HalalFinder instantly</p>
          <div className={styles.qrWrap}>
            <img
              src={`https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${encodeURIComponent(APP_URL)}&color=1B6B3A&bgcolor=FFFFFF&margin=10`}
              alt="QR Code"
              className={styles.qrImg}
            />
            <p className={styles.qrLabel}>Scan to open HalalFinder</p>
          </div>
          <button
            className={styles.downloadQrBtn}
            onClick={() => {
              const a = document.createElement('a');
              a.href = `https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=${encodeURIComponent(APP_URL)}&color=1B6B3A&bgcolor=FFFFFF&margin=20`;
              a.download = 'halalfinder-qr.png';
              a.target = '_blank';
              a.click();
            }}
          >
            Download QR Code
          </button>
        </div>

        {/* Share a specific restaurant */}
        {favRestaurants.length > 0 && (
          <div className={styles.card}>
            <div className={styles.cardTitle}>📍 Share a Saved Restaurant</div>
            <p className={styles.cardSub}>Share one of your favorite halal spots directly</p>
            <div className={styles.resList}>
              {favRestaurants.map((r) => (
                <div key={r.id} className={styles.resRow}>
                  <div className={styles.resInfo}>
                    <span className={styles.resName}>{r.name}</span>
                    <span className={styles.resCity}>{r.city.replace('_', ' ')}</span>
                  </div>
                  <div className={styles.resBtns}>
                    <button
                      className={`${styles.resShareBtn} ${copiedId === r.id ? styles.copied : ''}`}
                      onClick={() => copy(`Check out ${r.name} on HalalFinder! ${APP_URL}`, r.id)}
                    >
                      {copiedId === r.id ? <Check size={13} /> : <Copy size={13} />}
                      {copiedId === r.id ? 'Copied' : 'Copy Link'}
                    </button>
                    <a
                      href={`https://wa.me/?text=${encodeURIComponent(`🕌 Check out ${r.name} — a trusted halal restaurant in ${r.address}!\n\n${APP_URL}`)}`}
                      target="_blank"
                      rel="noopener noreferrer"
                      className={styles.waBtn}
                    >
                      💬 WhatsApp
                    </a>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {favRestaurants.length === 0 && (
          <div className={styles.card}>
            <div className={styles.cardTitle}>📍 Share a Restaurant</div>
            <div className={styles.emptyFav}>
              <p>Save some restaurants first, then share them directly with friends.</p>
              <button className={styles.exploreBtn} onClick={() => setActiveTab('home')}>
                Explore Restaurants
              </button>
            </div>
          </div>
        )}

        {/* Invite message */}
        <div className={styles.card}>
          <div className={styles.cardTitle}>✉️ Invite Message</div>
          <p className={styles.cardSub}>Copy this ready-made message to send to friends</p>
          <div className={styles.messageBox}>
            <p className={styles.messageText}>
              🕌 Assalamu Alaikum!{'\n\n'}
              I found a great app called <strong>HalalFinder</strong> that helps you find trusted halal restaurants in Dire Dawa, Addis Ababa, and Harar.{'\n\n'}
              ✅ Admin verified halal badges{'\n'}
              🗺️ Interactive map{'\n'}
              📶 Works offline too!{'\n\n'}
              Check it out: {APP_URL}
            </p>
          </div>
          <button
            className={`${styles.copyBtn} ${styles.fullWidth} ${copiedId === 'msg' ? styles.copied : ''}`}
            onClick={() => copy(
              `🕌 Assalamu Alaikum!\n\nI found a great app called HalalFinder that helps you find trusted halal restaurants in Dire Dawa, Addis Ababa, and Harar.\n\n✅ Admin verified halal badges\n🗺️ Interactive map\n📶 Works offline too!\n\nCheck it out: ${APP_URL}`,
              'msg'
            )}
          >
            {copiedId === 'msg' ? <Check size={15} /> : <Copy size={15} />}
            {copiedId === 'msg' ? 'Copied!' : 'Copy Message'}
          </button>
        </div>

        {/* Footer */}
        <div className={styles.footer}>
          <div className={styles.footerArabic}>جَزَاكَ اللَّهُ خَيْرًا</div>
          <p className={styles.footerText}>May Allah reward you for spreading halal awareness 🤲</p>
        </div>

      </div>
    </div>
  );
}
