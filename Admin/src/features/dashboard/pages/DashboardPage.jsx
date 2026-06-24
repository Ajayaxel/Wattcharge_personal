import React from 'react';
import StatsGrid from '../components/StatsGrid';
import GridLoadChart from '../components/GridLoadChart';
import ControlDeck from '../components/ControlDeck';

export default function DashboardPage() {
  return (
    <div className="space-y-6">
      {/* Stats widgets Row */}
      <StatsGrid />

      {/* Graphical Analytics and Active Charger Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <GridLoadChart />
        <ControlDeck />
      </div>
    </div>
  );
}
