import React, { useState, useEffect } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import { Plus, Edit, Trash2, Car, Layers, AlertCircle } from 'lucide-react';
import api from '../../../core/api/axios';
import Modal from '../../../shared/components/Modal/Modal';
import Button from '../../../shared/components/Button/Button';
import { showToastNotification } from '../../dashboard/dashboardSlice';

const DEMO_VEHICLES = [
  {
    id: 'demo_1',
    brand: 'BMW',
    modelName: 'iX Model',
    imageUrl: 'https://pngimg.com/uploads/bmw/bmw_PNG99525.png',
    type: 'SUV',
  },
  {
    id: 'demo_2',
    brand: 'BMW',
    modelName: 'iX1 Model',
    imageUrl: 'https://pngimg.com/uploads/bmw/bmw_PNG99546.png',
    type: 'SUV',
  },
  {
    id: 'demo_3',
    brand: 'Tesla',
    modelName: 'Model 3',
    imageUrl: 'https://pngimg.com/uploads/tesla_car/tesla_car_PNG11.png',
    type: 'Sedan',
  },
  {
    id: 'demo_4',
    brand: 'BYD',
    modelName: 'Han EV',
    imageUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c9/BYD_Han_EV_front_20210328.png/640px-BYD_Han_EV_front_20210328.png',
    type: 'Sedan',
  }
];

const INITIAL_FORM = {
  brand: 'BMW',
  modelName: '',
  imageUrl: '',
  type: 'SUV'
};

export default function VehiclesPage() {
  const dispatch = useDispatch();
  const { isDemoMode } = useSelector((state) => state.auth);

  const [vehicles, setVehicles] = useState([]);
  const [brands, setBrands] = useState([]);
  const [isLoading, setIsLoading] = useState(false);
  const [showModal, setShowModal] = useState(false);
  const [selectedVehicle, setSelectedVehicle] = useState(null); // null for create, object for edit
  const [formData, setFormData] = useState(INITIAL_FORM);
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Fetch vehicles and brands list
  const loadData = async () => {
    setIsLoading(true);
    if (isDemoMode) {
      setVehicles(DEMO_VEHICLES);
      setBrands([
        { name: 'Tesla' },
        { name: 'BMW' },
        { name: 'BYD' },
        { name: 'Volkswagen' }
      ]);
      setIsLoading(false);
      return;
    }

    try {
      // Fetch vehicles from Live API
      const response = await api.get('/vehicles');
      if (response.data && response.data.success) {
        setVehicles(response.data.data || []);
      }
      
      // Fetch brand metadata dynamically from API
      const brandResponse = await api.get('/vehicles/brands');
      if (brandResponse.data && brandResponse.data.success) {
        setBrands(brandResponse.data.data || []);
      }
    } catch (err) {
      console.error(err);
      dispatch(showToastNotification({ 
        message: err.response?.data?.message || 'Error syncing vehicles database.', 
        isError: true 
      }));
      // Fallback to demo items in case backend is loading/offline
      setVehicles(DEMO_VEHICLES);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, [isDemoMode]);

  // Open Modal for Create or Edit
  const openModal = (vehicle = null) => {
    if (vehicle) {
      setSelectedVehicle(vehicle);
      setFormData({
        brand: vehicle.brand,
        modelName: vehicle.modelName,
        imageUrl: vehicle.imageUrl,
        type: vehicle.type
      });
    } else {
      setSelectedVehicle(null);
      setFormData(INITIAL_FORM);
    }
    setShowModal(true);
  };

  const closeModal = () => {
    setShowModal(false);
    setSelectedVehicle(null);
    setFormData(INITIAL_FORM);
  };

  // Handles adding or editing
  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!formData.modelName.trim() || !formData.imageUrl.trim()) {
      dispatch(showToastNotification({ message: 'Please fill in all required fields.', isError: true }));
      return;
    }

    setIsSubmitting(true);

    if (isDemoMode) {
      if (selectedVehicle) {
        // Edit in demo
        setVehicles(prev => prev.map(v => v.id === selectedVehicle.id ? { ...v, ...formData } : v));
        dispatch(showToastNotification({ message: 'Vehicle updated successfully (Demo).', isError: false }));
      } else {
        // Add in demo
        const newV = {
          id: `demo_${Date.now()}`,
          ...formData
        };
        setVehicles(prev => [newV, ...prev]);
        dispatch(showToastNotification({ message: 'Vehicle added successfully (Demo).', isError: false }));
      }
      closeModal();
      setIsSubmitting(false);
      return;
    }

    try {
      if (selectedVehicle) {
        // Edit API call
        const response = await api.put(`/vehicles/${selectedVehicle.id}`, formData);
        if (response.data && response.data.success) {
          dispatch(showToastNotification({ message: 'Vehicle updated successfully.', isError: false }));
          loadData();
        }
      } else {
        // Create API call
        const response = await api.post('/vehicles', formData);
        if (response.data && response.data.success) {
          dispatch(showToastNotification({ message: 'Vehicle created successfully.', isError: false }));
          loadData();
        }
      }
      closeModal();
    } catch (err) {
      dispatch(showToastNotification({ 
        message: err.response?.data?.message || 'Error processing vehicle request.', 
        isError: true 
      }));
    } finally {
      setIsSubmitting(false);
    }
  };

  // Handles deleting
  const handleDelete = async (id) => {
    if (!window.confirm('Are you sure you want to delete this vehicle?')) return;

    if (isDemoMode) {
      setVehicles(prev => prev.filter(v => v.id !== id));
      dispatch(showToastNotification({ message: 'Vehicle deleted successfully (Demo).', isError: false }));
      return;
    }

    try {
      const response = await api.delete(`/vehicles/${id}`);
      if (response.data && response.data.success) {
        dispatch(showToastNotification({ message: 'Vehicle deleted successfully.', isError: false }));
        loadData();
      }
    } catch (err) {
      dispatch(showToastNotification({ 
        message: err.response?.data?.message || 'Error deleting vehicle.', 
        isError: true 
      }));
    }
  };

  const suvCount = vehicles.filter(v => v.type?.toUpperCase() === 'SUV').length;
  const sedanCount = vehicles.filter(v => v.type?.toUpperCase() === 'SEDAN').length;

  return (
    <div className="space-y-6">
      {/* 1. Quick Stats row */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all shadow-lg">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider block mb-2 font-bold">Total Fleet Vehicles</span>
          <h3 className="text-2xl font-black text-appTextLight">{vehicles.length}</h3>
        </div>
        <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all shadow-lg">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider block mb-2 font-bold">Total SUVs</span>
          <h3 className="text-2xl font-black text-appSecondary">{suvCount}</h3>
        </div>
        <div className="bg-appCard border border-white/5 rounded-2xl p-5 hover:border-appSecondary/35 transition-all shadow-lg">
          <span className="text-xs font-semibold text-appTextGray uppercase tracking-wider block mb-2 font-bold">Total Sedans</span>
          <h3 className="text-2xl font-black text-emerald-400">{sedanCount}</h3>
        </div>
      </div>

      {/* 2. Vehicles Table Card */}
      <div className="bg-appCard border border-white/5 rounded-2xl shadow-lg overflow-hidden">
        <div className="p-6 border-b border-white/5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
          <div>
            <h2 className="text-md font-bold">Fleet Management Registry</h2>
            <p className="text-xs text-appTextGray">View, add, modify, and delete connected vehicles available in user mobile app</p>
          </div>
          <button
            onClick={() => openModal()}
            className="flex items-center justify-center gap-2 px-4 py-2 bg-appSecondary hover:bg-appSecondary/90 text-black text-xs font-bold rounded-xl transition-all cursor-pointer shadow-lg shadow-appSecondary/10"
          >
            <Plus className="w-4 h-4" />
            Add Vehicle
          </button>
        </div>

        {/* Vehicles List Table */}
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse table-fixed min-w-[700px]">
            <thead>
              <tr className="border-b border-white/5 text-[10px] font-bold text-appTextGray uppercase tracking-wider bg-black/20">
                <th className="p-4 pl-6 w-1/4">Car model info</th>
                <th className="p-4 w-32">Brand</th>
                <th className="p-4 w-40">Vehicle Category</th>
                <th className="p-4 w-44 text-center">Car Image Preview</th>
                <th className="p-4 pr-6 text-right w-32">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-white/5 text-xs">
              {isLoading && vehicles.length === 0 ? (
                <tr>
                  <td colSpan="5" className="p-10 text-center text-appTextGray">
                    Syncing fleet registry...
                  </td>
                </tr>
              ) : vehicles.length === 0 ? (
                <tr>
                  <td colSpan="5" className="p-10 text-center text-appTextGray">
                    No vehicles found in fleet registry. Click "Add Vehicle" to register one.
                  </td>
                </tr>
              ) : (
                vehicles.map(v => (
                  <tr key={v.id || v._id} className="hover:bg-white/[0.02] transition-colors">
                    <td className="p-4 pl-6 truncate">
                      <div className="flex items-center gap-3">
                        <div className="w-8 h-8 rounded-full bg-appSecondary/10 border border-appSecondary/25 flex items-center justify-center font-bold text-appSecondary flex-shrink-0">
                          <Car className="w-4 h-4" />
                        </div>
                        <span className="font-bold text-appTextLight truncate" title={v.modelName}>{v.modelName}</span>
                      </div>
                    </td>
                    <td className="p-4 truncate">
                      <span className="px-2.5 py-0.5 rounded text-[10px] font-bold bg-white/5 border border-white/10 text-appTextLight">
                        {v.brand}
                      </span>
                    </td>
                    <td className="p-4 font-semibold text-appTextGray truncate">
                      <span className="flex items-center gap-1.5">
                        <Layers className="w-3.5 h-3.5 text-appSecondary flex-shrink-0" />
                        {v.type}
                      </span>
                    </td>
                    <td className="p-4 text-center">
                      <div 
                        className="rounded-lg overflow-hidden bg-black/40 border border-white/5 p-1 flex items-center justify-center mx-auto"
                        style={{ width: '80px', height: '40px', minWidth: '80px' }}
                      >
                        <img 
                          src={v.imageUrl} 
                          alt={v.modelName} 
                          className="max-h-full max-w-full object-contain"
                          onError={(e) => {
                            e.target.src = "https://images.unsplash.com/photo-1542282088-72c9c27ed0cd?auto=format&fit=crop&q=80&w=100";
                          }}
                        />
                      </div>
                    </td>
                    <td className="p-4 pr-6 text-right">
                      <div className="flex justify-end gap-2">
                        <button
                          onClick={() => openModal(v)}
                          className="p-2 text-appSecondary hover:bg-appSecondary/10 rounded-lg transition-all cursor-pointer border border-appSecondary/10"
                          title="Edit"
                        >
                          <Edit className="w-3.5 h-3.5" />
                        </button>
                        <button
                          onClick={() => handleDelete(v.id || v._id)}
                          className="p-2 text-red-400 hover:bg-red-950/20 rounded-lg transition-all cursor-pointer border border-red-500/10 hover:border-red-500/20"
                          title="Delete"
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* 3. Add / Edit Vehicle Modal Dialog */}
      <Modal
        show={showModal}
        onClose={closeModal}
        title={selectedVehicle ? 'Edit Fleet Vehicle' : 'Register New Fleet Vehicle'}
        icon={Car}
      >
        <form onSubmit={handleSubmit} className="space-y-4">
          {/* Brand select */}
          <div className="space-y-1.5">
            <label className="text-xs font-bold text-appTextGray block">Brand Logo *</label>
            <select
              value={formData.brand}
              onChange={(e) => setFormData(prev => ({ ...prev, brand: e.target.value }))}
              className="w-full px-4 py-3 bg-black border border-white/10 rounded-xl text-sm text-appTextLight focus:outline-none focus:border-appSecondary transition-all cursor-pointer"
            >
              <option value="Tesla">Tesla</option>
              <option value="BMW">BMW</option>
              <option value="BYD">BYD</option>
              <option value="Volkswagen">Volkswagen</option>
            </select>
          </div>

          {/* Model Name */}
          <div className="space-y-1.5">
            <label className="text-xs font-bold text-appTextGray block">Model Name *</label>
            <input
              type="text"
              placeholder="e.g. iX Model"
              value={formData.modelName}
              onChange={(e) => setFormData(prev => ({ ...prev, modelName: e.target.value }))}
              className="w-full px-4 py-3 bg-black border border-white/10 rounded-xl text-sm text-appTextLight focus:outline-none focus:border-appSecondary transition-all"
              required
            />
          </div>

          {/* Image URL */}
          <div className="space-y-1.5">
            <label className="text-xs font-bold text-appTextGray block">Image PNG URL *</label>
            <input
              type="url"
              placeholder="e.g. https://pngimg.com/uploads/..."
              value={formData.imageUrl}
              onChange={(e) => setFormData(prev => ({ ...prev, imageUrl: e.target.value }))}
              className="w-full px-4 py-3 bg-black border border-white/10 rounded-xl text-sm text-appTextLight focus:outline-none focus:border-appSecondary transition-all"
              required
            />
          </div>

          {/* Vehicle Category Type */}
          <div className="space-y-1.5">
            <label className="text-xs font-bold text-appTextGray block">Vehicle Category Type *</label>
            <div className="flex gap-4">
              <label className="flex items-center gap-2 text-sm font-bold text-appTextLight cursor-pointer">
                <input
                  type="radio"
                  name="type"
                  value="SUV"
                  checked={formData.type === 'SUV'}
                  onChange={(e) => setFormData(prev => ({ ...prev, type: e.target.value }))}
                  className="accent-appSecondary w-4 h-4 cursor-pointer"
                />
                SUV
              </label>
              <label className="flex items-center gap-2 text-sm font-bold text-appTextLight cursor-pointer">
                <input
                  type="radio"
                  name="type"
                  value="Sedan"
                  checked={formData.type === 'Sedan'}
                  onChange={(e) => setFormData(prev => ({ ...prev, type: e.target.value }))}
                  className="accent-appSecondary w-4 h-4 cursor-pointer"
                />
                Sedan
              </label>
            </div>
          </div>

          {/* Submit Actions */}
          <div className="flex gap-3 pt-4 border-t border-white/5">
            <Button
              variant="secondary"
              onClick={closeModal}
              disabled={isSubmitting}
            >
              Cancel
            </Button>
            <Button
              type="submit"
              variant="primary"
              disabled={isSubmitting}
            >
              {isSubmitting ? 'Processing...' : selectedVehicle ? 'Apply Edits' : 'Register Vehicle'}
            </Button>
          </div>
        </form>
      </Modal>
    </div>
  );
}
