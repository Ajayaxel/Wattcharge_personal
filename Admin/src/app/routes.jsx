import React from 'react';
import { useSelector } from 'react-redux';
import LoginPage from '../features/auth/pages/LoginPage';
import DashboardPage from '../features/dashboard/pages/DashboardPage';
import UsersPage from '../features/users/pages/UsersPage';
import VehiclesPage from '../features/vehicles/pages/VehiclesPage';
import SettingsPage from '../features/settings/pages/SettingsPage';
import ProfilePage from '../features/profile/pages/ProfilePage';
import PostsPage from '../features/posts/pages/PostsPage';
import ChatPage from '../features/chat/pages/ChatPage';
import NotificationPage from '../features/notification/pages/NotificationPage';
import TripsPage from '../features/trips/pages/TripsPage';
import PaymentPage from '../features/payment/pages/PaymentPage';

/**
 * Custom light state-based router.
 * Evaluates session authentication and switches primary panel views.
 */
export default function AppRoutes({ activeTab }) {
  const { isAuthenticated, isDemoMode } = useSelector((state) => state.auth);

  if (!isAuthenticated && !isDemoMode) {
    return <LoginPage />;
  }

  switch (activeTab) {
    case 'dashboard':
      return <DashboardPage />;
    case 'users':
      return <UsersPage />;
    case 'vehicles':
      return <VehiclesPage />;
    case 'settings':
      return <SettingsPage />;
    case 'profile':
      return <ProfilePage />;
    case 'posts':
      return <PostsPage />;
    case 'chat':
      return <ChatPage />;
    case 'notification':
      return <NotificationPage />;
    case 'trips':
      return <TripsPage />;
    case 'payment':
      return <PaymentPage />;
    default:
      return <DashboardPage />;
  }
}
