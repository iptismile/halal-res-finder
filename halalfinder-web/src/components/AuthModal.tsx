import { useState } from 'react';
import { X, Mail, Lock, User, Eye, EyeOff } from 'lucide-react';
import { useStore } from '../store/useStore';
import styles from './AuthModal.module.css';

export default function AuthModal() {
  const { setShowAuthModal, login } = useStore();
  const [mode, setMode] = useState<'login' | 'register'>('login');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    login(mode === 'register' ? name : email.split('@')[0]);
  };

  return (
    <div className={styles.overlay} onClick={() => setShowAuthModal(false)}>
      <div className={styles.modal} onClick={(e) => e.stopPropagation()}>
        <button className={styles.closeBtn} onClick={() => setShowAuthModal(false)}>
          <X size={18} />
        </button>

        {/* Logo */}
        <div className={styles.logoWrap}>
          <div className={styles.logoIcon}>🕌</div>
          <div className={styles.logoText}>HalalFinder</div>
          <div className={styles.logoSub}>
            {mode === 'login' ? 'Welcome back' : 'Join the community'}
          </div>
        </div>

        {/* Tabs */}
        <div className={styles.tabs}>
          <button
            className={`${styles.tab} ${mode === 'login' ? styles.tabActive : ''}`}
            onClick={() => setMode('login')}
          >Login</button>
          <button
            className={`${styles.tab} ${mode === 'register' ? styles.tabActive : ''}`}
            onClick={() => setMode('register')}
          >Register</button>
        </div>

        <form className={styles.form} onSubmit={handleSubmit}>
          {mode === 'register' && (
            <div className={styles.field}>
              <User size={16} color="var(--text-hint)" />
              <input
                type="text"
                placeholder="Full Name"
                value={name}
                onChange={(e) => setName(e.target.value)}
                required
              />
            </div>
          )}
          <div className={styles.field}>
            <Mail size={16} color="var(--text-hint)" />
            <input
              type="email"
              placeholder="Email address"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </div>
          <div className={styles.field}>
            <Lock size={16} color="var(--text-hint)" />
            <input
              type={showPass ? 'text' : 'password'}
              placeholder="Password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
            <button type="button" className={styles.eyeBtn} onClick={() => setShowPass(!showPass)}>
              {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
            </button>
          </div>

          <button type="submit" className={styles.submitBtn}>
            {mode === 'login' ? 'Login' : 'Create Account'}
          </button>
        </form>

        <div className={styles.divider}><span>or</span></div>

        <button className={styles.googleBtn} onClick={() => login('Google User')}>
          <span style={{ fontSize: 20 }}>G</span> Continue with Google
        </button>

        <button className={styles.guestBtn} onClick={() => setShowAuthModal(false)}>
          Continue as Guest
        </button>
      </div>
    </div>
  );
}
