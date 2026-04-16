interface Props {
  rating: number;
  size?: number;
  showNumber?: boolean;
  reviewCount?: number;
}

export default function StarRating({ rating, size = 14, showNumber = true, reviewCount }: Props) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: '4px' }}>
      <div style={{ display: 'flex', gap: '1px' }}>
        {[1, 2, 3, 4, 5].map((s) => (
          <span key={s} style={{
            fontSize: size,
            color: s <= Math.round(rating) ? '#D4AF37' : '#E5E7EB',
          }}>★</span>
        ))}
      </div>
      {showNumber && (
        <span style={{ fontSize: size, fontWeight: 700, color: 'var(--text-primary)' }}>
          {rating.toFixed(1)}
        </span>
      )}
      {reviewCount !== undefined && (
        <span style={{ fontSize: size - 1, color: 'var(--text-hint)' }}>
          ({reviewCount})
        </span>
      )}
    </div>
  );
}
