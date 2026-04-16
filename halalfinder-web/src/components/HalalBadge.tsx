import type { HalalStatus } from '../types';

const configs: Record<HalalStatus, { label: string; bg: string; color: string; icon: string }> = {
  adminVerified: { label: 'Halal ✓', bg: '#DCFCE7', color: '#16A34A', icon: '✅' },
  communityTrusted: { label: 'Trusted', bg: '#E0F2FE', color: '#0284C7', icon: '👥' },
  reported: { label: 'Reported', bg: '#FEF3C7', color: '#D97706', icon: '⚠️' },
  unverified: { label: 'Unverified', bg: '#F3F4F6', color: '#6B7280', icon: '❓' },
};

interface Props {
  status: HalalStatus;
  small?: boolean;
}

export default function HalalBadge({ status, small = false }: Props) {
  const c = configs[status];
  return (
    <span style={{
      display: 'inline-flex',
      alignItems: 'center',
      gap: '4px',
      background: c.bg,
      color: c.color,
      borderRadius: small ? '6px' : '8px',
      padding: small ? '2px 7px' : '4px 10px',
      fontSize: small ? '11px' : '12px',
      fontWeight: 700,
      whiteSpace: 'nowrap',
    }}>
      {c.label}
    </span>
  );
}
