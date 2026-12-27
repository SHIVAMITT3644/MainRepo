import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from 'react';

import authService from '../services/auth/auth_service';
import storage from '../utils/storage';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => storage.getUser());
  const [accessToken, setAccessToken] = useState(() =>
    storage.getToken(),
  );
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!accessToken || !user || user.role !== 'admin') {
      storage.clearSession();
      setUser(null);
      setAccessToken(null);
    }

    setLoading(false);
  }, []);

  const login = useCallback(async (credentials) => {
    const result = await authService.login(credentials);

    storage.setToken(result.accessToken);
    storage.setUser(result.user);

    setAccessToken(result.accessToken);
    setUser(result.user);

    return result.user;
  }, []);

  const logout = useCallback(() => {
    storage.clearSession();
    setAccessToken(null);
    setUser(null);
  }, []);

  const value = useMemo(
    () => ({
      user,
      accessToken,
      loading,
      isAuthenticated: Boolean(accessToken && user?.role === 'admin'),
      login,
      logout,
    }),
    [user, accessToken, loading, login, logout],
  );

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);

  if (!context) {
    throw new Error('useAuth must be used inside AuthProvider');
  }

  return context;
}
