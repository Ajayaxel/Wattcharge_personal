import React from 'react';
import { Zap, Activity, CheckCircle } from 'lucide-react';

export default function StatsGrid() {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
      {/* Stat Item 1 */}
      <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all group shadow-lg">
        <div className="flex justify-between items-start mb-3">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider">Active Chargers</span>
          <div className="p-2 bg-appSecondary/10 rounded-lg text-appSecondary group-hover:scale-110 transition-transform">
            <Zap className="w-4 h-4" />
          </div>
        </div>
        <h3 className="text-2xl font-black text-appTextLight">89</h3>
        <p className="text-[10px] text-appTextGray mt-1">
          Across 14 station hubs
        </p>
      </div>

      {/* Stat Item 2 */}
      <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all group shadow-lg">
        <div className="flex justify-between items-start mb-3">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider">Total Power Delivered</span>
          <div className="p-2 bg-appSecondary/10 rounded-lg text-appSecondary group-hover:scale-110 transition-transform">
            <Activity className="w-4 h-4" />
          </div>
        </div>
        <h3 className="text-2xl font-black text-appTextLight">2,481 kW</h3>
        <p className="text-[10px] text-appTextGray mt-1">
          Delivered past 24 hours
        </p>
      </div>

      {/* Stat Item 3 */}
      <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all group shadow-lg">
        <div className="flex justify-between items-start mb-3">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider">Admin System Status</span>
          <div className="p-2 bg-appSecondary/10 rounded-lg text-appSecondary group-hover:scale-110 transition-transform">
            <CheckCircle className="w-4 h-4" />
          </div>
        </div>
        <h3 className="text-2xl font-black text-appSecondary">ONLINE</h3>
        <p className="text-[10px] text-appTextGray mt-1">
          API latency: 14ms
        </p>
      </div>
    </div>
  );
}
