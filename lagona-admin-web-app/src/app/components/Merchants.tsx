'use client'

import { useState, useEffect } from 'react'
import { Merchant, merchantService } from '@/services/merchantService'
import { format } from 'date-fns'
import { toast } from 'sonner'
import { auditService } from '@/services/auditService'
import AuditHistory from './AuditHistory'
import MapVisualization from './MapVisualization'
import LocationDetailsModal from './LocationDetailsModal'
import { createPortal } from 'react-dom'
import { formatTo12Hour, formatOperatingHours, getOperatingStatus } from '@/utils/timeFormatter'

export default function Merchants() {
  const [merchants, setMerchants] = useState<Merchant[]>([])
  const [loading, setLoading] = useState(true)
  const [showAddModal, setShowAddModal] = useState(false)
  const [showEditModal, setShowEditModal] = useState(false)
  const [showDetailsModal, setShowDetailsModal] = useState(false)
  const [showDocumentsModal, setShowDocumentsModal] = useState(false)
  const [selectedMerchant, setSelectedMerchant] = useState<Merchant | null>(null)
  const [statistics, setStatistics] = useState<any>(null)
  const [activeTab, setActiveTab] = useState<'all' | 'pending' | 'active' | 'suspended'>('all')

  // Dropdown states
  const [openDropdown, setOpenDropdown] = useState<string | null>(null)
  const [dropdownPosition, setDropdownPosition] = useState<{[key: string]: 'up' | 'down'}>({})
  const [dropdownCoords, setDropdownCoords] = useState<{[key: string]: {top: number, left: number, right?: number}}>({})
  const [selectedMerchantForDropdown, setSelectedMerchantForDropdown] = useState<Merchant | null>(null)

  // New modal states
  const [showLocationModal, setShowLocationModal] = useState(false)
  const [showMapVisualization, setShowMapVisualization] = useState(false)
  const [selectedMerchantForLocation, setSelectedMerchantForLocation] = useState<Merchant | null>(null)
  const [showAuditModal, setShowAuditModal] = useState(false)
  const [auditEntityId, setAuditEntityId] = useState<string>('')
  const [auditEntityName, setAuditEntityName] = useState<string>('')
  const [showStatusModal, setShowStatusModal] = useState(false)
  const [selectedMerchantForStatus, setSelectedMerchantForStatus] = useState<Merchant | null>(null)
  const [newStatus, setNewStatus] = useState('')
  const [statusChangeReason, setStatusChangeReason] = useState('')
  const [statusLoading, setStatusLoading] = useState(false)
  const [statusError, setStatusError] = useState<string | null>(null)
  const [statusSuccess, setStatusSuccess] = useState<string | null>(null)
  const [showCommissionModal, setShowCommissionModal] = useState(false)
  const [selectedMerchantForCommission, setSelectedMerchantForCommission] = useState<Merchant | null>(null)
  const [newCommissionRate, setNewCommissionRate] = useState(0)
  const [commissionChangeReason, setCommissionChangeReason] = useState('')

  // Delete modal states
  const [showDeleteModal, setShowDeleteModal] = useState(false)
  const [merchantToDelete, setMerchantToDelete] = useState<Merchant | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)
  const [deleteError, setDeleteError] = useState<string | null>(null)
  const [deleteConfirmationName, setDeleteConfirmationName] = useState('')
  
  const [formData, setFormData] = useState({
    business_name: '',
    business_type: 'restaurant',
    business_description: '',
    email: '',
    phone_number: '',
    address: '',
    commission_rate: 15,
    minimum_order: 150,
    delivery_radius: 5,
    operating_hours: {
      monday: { open: '09:00', close: '21:00', is_closed: false },
      tuesday: { open: '09:00', close: '21:00', is_closed: false },
      wednesday: { open: '09:00', close: '21:00', is_closed: false },
      thursday: { open: '09:00', close: '21:00', is_closed: false },
      friday: { open: '09:00', close: '21:00', is_closed: false },
      saturday: { open: '09:00', close: '21:00', is_closed: false },
      sunday: { open: '09:00', close: '21:00', is_closed: false }
    } as any
  })

  const businessTypes = [
    { value: 'restaurant', label: 'Restaurant' },
    { value: 'grocery', label: 'Grocery Store' },
    { value: 'pharmacy', label: 'Pharmacy' },
    { value: 'retail', label: 'Retail Store' },
    { value: 'bakery', label: 'Bakery' },
    { value: 'other', label: 'Other' }
  ]

  const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']
  const dayLabels = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']

  useEffect(() => {
    fetchMerchants()
    fetchStatistics()
  }, [])

  // Handle clicking outside dropdown to close it
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (openDropdown) {
        const target = event.target as Element

        // Check if click is inside any dropdown or dropdown trigger
        const isDropdownClick = target.closest('.dropdown-container') ||
                               target.closest('[data-dropdown-content="true"]')

        if (!isDropdownClick) {
          setOpenDropdown(null)
          setSelectedMerchantForDropdown(null)
        }
      }
    }

    if (openDropdown) {
      document.addEventListener('mousedown', handleClickOutside)
      return () => document.removeEventListener('mousedown', handleClickOutside)
    }
  }, [openDropdown])

  // Toggle dropdown for specific merchant with comprehensive viewport boundary detection
  const toggleDropdown = (merchantId: string, event: React.MouseEvent) => {
    if (openDropdown === merchantId) {
      setOpenDropdown(null)
      setSelectedMerchantForDropdown(null)
      return
    }

    // Find and store the selected merchant
    const merchant = merchants.find(m => m.id === merchantId)
    if (!merchant) {
      console.error('Merchant not found for ID:', merchantId)
      return
    }
    setSelectedMerchantForDropdown(merchant)

    // Calculate smart positioning with absolute coordinates for portal
    const button = event.currentTarget as HTMLElement;
    const buttonRect = button.getBoundingClientRect();

    // Estimate dropdown height (approximately 280px for 8 items + separators) and width
    const dropdownHeight = 280;
    const dropdownWidth = 224; // w-56 = 14rem = 224px
    const viewportHeight = window.innerHeight;
    const viewportWidth = window.innerWidth;

    // Calculate available space in all directions
    const spaceBelow = viewportHeight - buttonRect.bottom;
    const spaceAbove = buttonRect.top;
    const spaceRight = viewportWidth - buttonRect.right;
    const spaceLeft = buttonRect.left;

    // Decide vertical positioning: show upward if not enough space below and enough space above
    const shouldShowUp = spaceBelow < dropdownHeight && spaceAbove > dropdownHeight;

    // Calculate horizontal positioning: prefer right alignment but switch if not enough space
    const shouldAlignRight = spaceRight >= dropdownWidth;

    let top: number;
    let left: number;
    let right: number | undefined;

    // Vertical positioning with boundary protection
    if (shouldShowUp) {
      top = buttonRect.top - dropdownHeight - 8; // 8px gap
    } else {
      top = buttonRect.bottom + 8; // 8px gap
    }

    // Horizontal positioning with comprehensive fallbacks
    if (shouldAlignRight) {
      left = buttonRect.right - dropdownWidth;
    } else {
      left = Math.max(8, buttonRect.left); // Ensure it doesn't go off-screen
      // If still not enough space, adjust width dynamically
      if (left + dropdownWidth > viewportWidth - 8) {
        right = 8;
        left = Math.max(8, viewportWidth - dropdownWidth - 8);
      }
    }

    // Ensure dropdown doesn't go above viewport or below viewport
    top = Math.max(8, Math.min(top, viewportHeight - dropdownHeight - 8));
    left = Math.max(8, Math.min(left, viewportWidth - dropdownWidth - 8));

    setDropdownPosition({ [merchantId]: shouldShowUp ? 'up' : 'down' });
    setDropdownCoords({
      [merchantId]: {
        top,
        left,
        right
      }
    });

    setOpenDropdown(merchantId);
  }

  const fetchMerchants = async () => {
    try {
      setLoading(true)
      const data = await merchantService.getAllMerchants()
      setMerchants(data)
    } catch (error) {
      console.error('Error fetching merchants:', error)
      toast.error('Failed to load merchants')
    } finally {
      setLoading(false)
    }
  }

  const fetchStatistics = async () => {
    try {
      const stats = await merchantService.getMerchantStatistics()
      setStatistics(stats)
    } catch (error) {
      console.error('Error fetching statistics:', error)
    }
  }

  const handleAddMerchant = async () => {
    try {
      await merchantService.createMerchant(formData)
      toast.success('Merchant added successfully')
      setShowAddModal(false)
      resetForm()
      fetchMerchants()
      fetchStatistics()
    } catch (error: any) {
      toast.error(error.message || 'Failed to add merchant')
    }
  }

  const handleUpdateMerchant = async () => {
    if (!selectedMerchant) return
    
    try {
      await merchantService.updateMerchant(selectedMerchant.id, {
        business_description: formData.business_description,
        phone_number: formData.phone_number,
        address: formData.address,
        operating_hours: formData.operating_hours,
        commission_rate: formData.commission_rate,
        minimum_order: formData.minimum_order,
        delivery_radius: formData.delivery_radius
      })
      toast.success('Merchant updated successfully')
      setShowEditModal(false)
      resetForm()
      fetchMerchants()
    } catch (error: any) {
      toast.error(error.message || 'Failed to update merchant')
    }
  }

  const handleApproveMerchant = async (id: string) => {
    try {
      await merchantService.approveMerchant(id, 'admin-1')
      toast.success('Merchant approved successfully')
      fetchMerchants()
      fetchStatistics()
    } catch (error: any) {
      toast.error(error.message || 'Failed to approve merchant')
    }
  }

  const handleRejectMerchant = async (id: string) => {
    const reason = prompt('Please provide a reason for rejection:')
    if (!reason) return
    
    try {
      await merchantService.rejectMerchant(id, reason, 'admin-1')
      toast.success('Merchant rejected')
      fetchMerchants()
      fetchStatistics()
    } catch (error: any) {
      toast.error(error.message || 'Failed to reject merchant')
    }
  }

  const handleDeleteClick = (merchant: Merchant) => {
    setMerchantToDelete(merchant)
    setDeleteError(null)
    setDeleteConfirmationName('')
    setShowDeleteModal(true)
  }

  const handleDeleteConfirm = async () => {
    if (!merchantToDelete) return

    // Check if name confirmation matches
    if (deleteConfirmationName !== merchantToDelete.business_name) {
      setDeleteError('Please type the exact merchant name to confirm deletion')
      return
    }

    try {
      setIsDeleting(true)
      setDeleteError(null)

      await merchantService.deleteMerchant(merchantToDelete.id, 'admin-1') // TODO: Get from auth context

      toast.success('Merchant deleted successfully')
      setShowDeleteModal(false)
      setMerchantToDelete(null)
      setDeleteConfirmationName('')

      // Refresh the list
      await fetchMerchants()
      await fetchStatistics()

    } catch (err: any) {
      console.error('Error deleting merchant:', err)
      setDeleteError(err.message || 'Failed to delete merchant')
    } finally {
      setIsDeleting(false)
    }
  }

  const handleDeleteCancel = () => {
    setShowDeleteModal(false)
    setMerchantToDelete(null)
    setDeleteError(null)
    setDeleteConfirmationName('')
    setIsDeleting(false)
  }

  const resetForm = () => {
    setFormData({
      business_name: '',
      business_type: 'restaurant',
      business_description: '',
      email: '',
      phone_number: '',
      address: '',
      commission_rate: 15,
      minimum_order: 150,
      delivery_radius: 5,
      operating_hours: {
        monday: { open: '09:00', close: '21:00', is_closed: false },
        tuesday: { open: '09:00', close: '21:00', is_closed: false },
        wednesday: { open: '09:00', close: '21:00', is_closed: false },
        thursday: { open: '09:00', close: '21:00', is_closed: false },
        friday: { open: '09:00', close: '21:00', is_closed: false },
        saturday: { open: '09:00', close: '21:00', is_closed: false },
        sunday: { open: '09:00', close: '21:00', is_closed: false }
      }
    })
    setSelectedMerchant(null)
  }

  const openEditModal = (merchant: Merchant) => {
    setSelectedMerchant(merchant)

    // Ensure operating_hours has a default structure if it's null/undefined
    const defaultOperatingHours = {
      monday: { open: '09:00', close: '21:00', is_closed: false },
      tuesday: { open: '09:00', close: '21:00', is_closed: false },
      wednesday: { open: '09:00', close: '21:00', is_closed: false },
      thursday: { open: '09:00', close: '21:00', is_closed: false },
      friday: { open: '09:00', close: '21:00', is_closed: false },
      saturday: { open: '09:00', close: '21:00', is_closed: false },
      sunday: { open: '09:00', close: '21:00', is_closed: false }
    }

    setFormData({
      business_name: merchant.business_name,
      business_type: merchant.business_type,
      business_description: merchant.business_description,
      email: merchant.email,
      phone_number: merchant.phone_number,
      address: merchant.address,
      commission_rate: merchant.commission_rate,
      minimum_order: merchant.minimum_order,
      delivery_radius: merchant.delivery_radius,
      operating_hours: merchant.operating_hours || defaultOperatingHours
    })
    setShowEditModal(true)
  }

  const openDetailsModal = (merchant: Merchant) => {
    setSelectedMerchant(merchant)
    setShowDetailsModal(true)
  }

  const handleViewLocationClick = (merchant: Merchant) => {
    setSelectedMerchantForLocation(merchant)
    setShowMapVisualization(true)
  }

  const handleViewHistoryClick = (merchant: Merchant) => {
    setAuditEntityId(merchant.id)
    setAuditEntityName(merchant.business_name)
    setShowAuditModal(true)
  }

  const handleStatusChangeClick = (merchant: Merchant) => {
    setSelectedMerchantForStatus(merchant)
    setNewStatus(merchant.status)
    setStatusChangeReason('')
    setStatusError(null)
    setStatusSuccess(null)
    setShowStatusModal(true)
  }

  const handleCommissionChangeClick = (merchant: Merchant) => {
    setSelectedMerchantForCommission(merchant)
    setNewCommissionRate(merchant.commission_rate)
    setCommissionChangeReason('')
    setShowCommissionModal(true)
  }


  const filteredMerchants = merchants.filter(merchant => {
    if (activeTab === 'all') return true
    return merchant.status === activeTab
  })

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'active': return 'bg-green-100 text-green-800'
      case 'pending': return 'bg-yellow-100 text-yellow-800'
      case 'rejected': return 'bg-red-100 text-red-800'
      case 'suspended': return 'bg-orange-100 text-orange-800'
      case 'inactive': return 'bg-gray-100 text-gray-800'
      default: return 'bg-gray-100 text-gray-800'
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Statistics Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="bg-white rounded-lg shadow p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-medium text-gray-600">Total Merchants</p>
              <p className="text-2xl font-semibold text-gray-900">
                {statistics?.totalMerchants || 0}
              </p>
            </div>
            <div className="p-3 bg-blue-100 rounded-full">
              <svg className="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
              </svg>
            </div>
          </div>
          <p className="mt-2 text-sm text-gray-500">
            {statistics?.activeMerchants || 0} active
          </p>
        </div>

        <div className="bg-white rounded-lg shadow p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-medium text-gray-600">Pending Approval</p>
              <p className="text-2xl font-semibold text-gray-900">
                {statistics?.pendingMerchants || 0}
              </p>
            </div>
            <div className="p-3 bg-yellow-100 rounded-full">
              <svg className="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
          </div>
        </div>

        <div className="bg-white rounded-lg shadow p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-medium text-gray-600">Total Revenue</p>
              <p className="text-2xl font-semibold text-gray-900">
                ₱{(statistics?.totalRevenue || 0).toLocaleString()}
              </p>
            </div>
            <div className="p-3 bg-green-100 rounded-full">
              <svg className="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
          </div>
          <p className="mt-2 text-sm text-gray-500">
            {statistics?.totalOrders || 0} total orders
          </p>
        </div>

        <div className="bg-white rounded-lg shadow p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-medium text-gray-600">Average Rating</p>
              <p className="text-2xl font-semibold text-gray-900">
                {statistics?.averageRating || 0}★
              </p>
            </div>
            <div className="p-3 bg-purple-100 rounded-full">
              <svg className="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M11.049 2.927c.3-.921 1.603-.921 1.902 0l1.519 4.674a1 1 0 00.95.69h4.915c.969 0 1.371 1.24.588 1.81l-3.976 2.888a1 1 0 00-.363 1.118l1.518 4.674c.3.922-.755 1.688-1.538 1.118l-3.976-2.888a1 1 0 00-1.176 0l-3.976 2.888c-.783.57-1.838-.196-1.538-1.118l1.518-4.674a1 1 0 00-.363-1.118l-3.976-2.888c-.784-.57-.38-1.81.588-1.81h4.914a1 1 0 00.951-.69l1.519-4.674z" />
              </svg>
            </div>
          </div>
        </div>
      </div>

      {/* Main Content */}
      <div className="bg-white shadow rounded-lg">
        <div className="px-6 py-4 border-b border-gray-200">
          <div className="flex items-center justify-between">
            <div className="flex items-center space-x-4">
              <h2 className="text-xl font-semibold text-gray-900">Merchants</h2>
              <div className="flex space-x-1">
                {(['all', 'pending', 'active', 'suspended'] as const).map((tab) => (
                  <button
                    key={tab}
                    onClick={() => setActiveTab(tab)}
                    className={`px-3 py-2 rounded-lg text-sm font-medium capitalize transition-colors ${
                      activeTab === tab
                        ? 'bg-blue-100 text-blue-700'
                        : 'text-gray-500 hover:text-gray-700 hover:bg-gray-100'
                    }`}
                  >
                    {tab === 'all' ? 'All' : tab}
                    {tab !== 'all' && (
                      <span className="ml-1 px-2 py-1 text-xs bg-gray-200 rounded-full">
                        {statistics && statistics[`${tab}Merchants`]}
                      </span>
                    )}
                  </button>
                ))}
              </div>
            </div>
            <button
              onClick={() => setShowAddModal(true)}
              className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors flex items-center space-x-2"
            >
              <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 4v16m8-8H4" />
              </svg>
              <span>Add Merchant</span>
            </button>
          </div>
        </div>

        {/* Merchants Table */}
        <div className="overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-200">
            <thead className="bg-gray-50">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Business
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Type
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Contact
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Commission
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Orders
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Rating
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Status
                </th>
                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                  Actions
                </th>
              </tr>
            </thead>
            <tbody className="bg-white divide-y divide-gray-200">
              {filteredMerchants.map((merchant) => (
                <tr key={merchant.id}>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <div className="flex items-center">
                      <div className="w-10 h-10 bg-gray-200 rounded-lg flex items-center justify-center">
                        <svg className="w-6 h-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                        </svg>
                      </div>
                      <div className="ml-4">
                        <div className="text-sm font-medium text-gray-900">
                          {merchant.business_name}
                        </div>
                        <div className="text-sm text-gray-500 truncate max-w-xs">
                          {merchant.address}
                        </div>
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900 capitalize">
                    {merchant.business_type}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <div className="text-sm text-gray-900">{merchant.email}</div>
                    <div className="text-sm text-gray-500">{merchant.phone_number}</div>
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {merchant.commission_rate}%
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {merchant.total_orders.toLocaleString()}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                    {merchant.average_rating > 0 ? `${merchant.average_rating}★ (${merchant.rating_count})` : 'No ratings'}
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <span className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${getStatusColor(merchant.status)}`}>
                      {merchant.status}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <div className="relative dropdown-container">
                      {/* Three dots button */}
                      <button
                        onClick={(e) => toggleDropdown(merchant.id, e)}
                        className="flex items-center justify-center w-10 h-10 rounded-lg border border-gray-200 hover:border-gray-300 hover:bg-gray-50 transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-1"
                        aria-label={`More actions for ${merchant.business_name}`}
                        title="More actions"
                      >
                        <svg className="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 5v.01M12 12v.01M12 19v.01" />
                        </svg>
                      </button>

                      {/* Dropdown will be rendered via portal */}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Add/Edit Merchant Modal */}
      {(showAddModal || showEditModal) && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto p-6 shadow-2xl">
            <h3 className="text-lg font-semibold mb-4">
              {showAddModal ? 'Add New Merchant' : 'Edit Merchant'}
            </h3>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              {/* Left Column */}
              <div className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Business Name
                  </label>
                  <input
                    type="text"
                    value={formData.business_name}
                    onChange={(e) => setFormData({ ...formData, business_name: e.target.value })}
                    disabled={showEditModal}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 disabled:bg-gray-100"
                    placeholder="Enter business name"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Business Type
                  </label>
                  <select
                    value={formData.business_type}
                    onChange={(e) => setFormData({ ...formData, business_type: e.target.value })}
                    disabled={showEditModal}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 disabled:bg-gray-100"
                  >
                    {businessTypes.map((type) => (
                      <option key={type.value} value={type.value}>
                        {type.label}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Business Description
                  </label>
                  <textarea
                    value={formData.business_description}
                    onChange={(e) => setFormData({ ...formData, business_description: e.target.value })}
                    rows={3}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="Describe your business"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Email
                  </label>
                  <input
                    type="email"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    disabled={showEditModal}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500 disabled:bg-gray-100"
                    placeholder="Enter email address"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Phone Number
                  </label>
                  <input
                    type="text"
                    value={formData.phone_number}
                    onChange={(e) => setFormData({ ...formData, phone_number: e.target.value })}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="Enter phone number"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Address
                  </label>
                  <input
                    type="text"
                    value={formData.address}
                    onChange={(e) => setFormData({ ...formData, address: e.target.value })}
                    className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="Enter business address"
                  />
                </div>
              </div>

              {/* Right Column */}
              <div className="space-y-4">
                <div className="grid grid-cols-3 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Commission Rate (%)
                    </label>
                    <input
                      type="number"
                      value={formData.commission_rate}
                      onChange={(e) => setFormData({ ...formData, commission_rate: parseFloat(e.target.value) })}
                      className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                      min="0"
                      max="30"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Minimum Order (₱)
                    </label>
                    <input
                      type="number"
                      value={formData.minimum_order}
                      onChange={(e) => setFormData({ ...formData, minimum_order: parseFloat(e.target.value) })}
                      className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                      min="0"
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Delivery Radius (km)
                    </label>
                    <input
                      type="number"
                      value={formData.delivery_radius}
                      onChange={(e) => setFormData({ ...formData, delivery_radius: parseFloat(e.target.value) })}
                      className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                      min="0"
                    />
                  </div>
                </div>

                {/* Operating Hours */}
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-3">
                    Operating Hours
                  </label>
                  <div className="space-y-2">
                    {days.map((day, index) => (
                      <div key={day} className="flex items-center space-x-3">
                        <div className="w-20 text-sm font-medium text-gray-700 capitalize">
                          {dayLabels[index].substring(0, 3)}
                        </div>
                        <input
                          type="checkbox"
                          checked={formData.operating_hours && formData.operating_hours[day] ? !formData.operating_hours[day].is_closed : true}
                          onChange={(e) => setFormData({
                            ...formData,
                            operating_hours: {
                              ...formData.operating_hours,
                              [day]: {
                                ...(formData.operating_hours?.[day] || { open: '09:00', close: '21:00' }),
                                is_closed: !e.target.checked
                              }
                            }
                          })}
                          className="rounded border-gray-300"
                        />
                        <input
                          type="time"
                          value={formData.operating_hours?.[day]?.open || '09:00'}
                          onChange={(e) => setFormData({
                            ...formData,
                            operating_hours: {
                              ...formData.operating_hours,
                              [day]: {
                                ...(formData.operating_hours?.[day] || { open: '09:00', close: '21:00', is_closed: false }),
                                open: e.target.value
                              }
                            }
                          })}
                          disabled={formData.operating_hours?.[day]?.is_closed || false}
                          className="px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                        />
                        <span className="text-gray-500">to</span>
                        <input
                          type="time"
                          value={formData.operating_hours?.[day]?.close || '21:00'}
                          onChange={(e) => setFormData({
                            ...formData,
                            operating_hours: {
                              ...formData.operating_hours,
                              [day]: {
                                ...(formData.operating_hours?.[day] || { open: '09:00', close: '21:00', is_closed: false }),
                                close: e.target.value
                              }
                            }
                          })}
                          disabled={formData.operating_hours?.[day]?.is_closed || false}
                          className="px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                        />
                        {formData.operating_hours?.[day]?.is_closed ? (
                          <span className="text-gray-500 text-sm">Closed</span>
                        ) : (
                          <span className="text-gray-600 text-xs ml-2">
                            {formatTo12Hour(formData.operating_hours?.[day]?.open || '09:00')} - {formatTo12Hour(formData.operating_hours?.[day]?.close || '21:00')}
                          </span>
                        )}
                      </div>
                    ))}
                  </div>
                </div>
              </div>
            </div>

            <div className="flex justify-end space-x-3 mt-6">
              <button
                onClick={() => {
                  setShowAddModal(false)
                  setShowEditModal(false)
                  resetForm()
                }}
                className="px-4 py-2 text-gray-700 bg-gray-200 rounded-lg hover:bg-gray-300"
              >
                Cancel
              </button>
              <button
                onClick={showAddModal ? handleAddMerchant : handleUpdateMerchant}
                className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
              >
                {showAddModal ? 'Add Merchant' : 'Update Merchant'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Details Modal */}
      {showDetailsModal && selectedMerchant && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto p-6 shadow-2xl">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-lg font-semibold">Merchant Details</h3>
              <button
                onClick={() => setShowDetailsModal(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            
            <div className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-gray-500">Business Name</label>
                  <p className="text-gray-900">{selectedMerchant.business_name}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Business Type</label>
                  <p className="text-gray-900 capitalize">{selectedMerchant.business_type}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Email</label>
                  <p className="text-gray-900">{selectedMerchant.email}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Phone</label>
                  <p className="text-gray-900">{selectedMerchant.phone_number}</p>
                </div>
              </div>
              
              <div>
                <label className="text-sm font-medium text-gray-500">Address</label>
                <p className="text-gray-900">{selectedMerchant.address}</p>
              </div>
              
              <div>
                <label className="text-sm font-medium text-gray-500">Description</label>
                <p className="text-gray-900">{selectedMerchant.business_description}</p>
              </div>
              
              <div className="grid grid-cols-3 gap-4">
                <div>
                  <label className="text-sm font-medium text-gray-500">Commission Rate</label>
                  <p className="text-gray-900">{selectedMerchant.commission_rate}%</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Min Order</label>
                  <p className="text-gray-900">₱{selectedMerchant.minimum_order}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Delivery Radius</label>
                  <p className="text-gray-900">{selectedMerchant.delivery_radius}km</p>
                </div>
              </div>
              
              <div className="grid grid-cols-3 gap-4">
                <div>
                  <label className="text-sm font-medium text-gray-500">Total Orders</label>
                  <p className="text-gray-900">{selectedMerchant.total_orders.toLocaleString()}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Total Revenue</label>
                  <p className="text-gray-900">₱{selectedMerchant.total_revenue.toLocaleString()}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-gray-500">Rating</label>
                  <p className="text-gray-900">
                    {selectedMerchant.average_rating > 0 
                      ? `${selectedMerchant.average_rating}★ (${selectedMerchant.rating_count} reviews)`
                      : 'No ratings yet'
                    }
                  </p>
                </div>
              </div>
              
              <div>
                <label className="text-sm font-medium text-gray-500 block mb-2">Operating Hours</label>
                <div className="grid grid-cols-1 gap-1">
                  {days.map((day, index) => (
                    <div key={day} className="flex justify-between text-sm">
                      <span className="font-medium capitalize">{dayLabels[index]}:</span>
                      <span>
                        {selectedMerchant.operating_hours && selectedMerchant.operating_hours[day]
                          ? selectedMerchant.operating_hours[day].is_closed
                            ? 'Closed'
                            : `${formatTo12Hour(selectedMerchant.operating_hours[day].open)} - ${formatTo12Hour(selectedMerchant.operating_hours[day].close)}`
                          : 'Not set'
                        }
                      </span>
                    </div>
                  ))}
                </div>
              </div>
              
              <div>
                <label className="text-sm font-medium text-gray-500">Status</label>
                <span className={`ml-2 px-2 py-1 text-xs font-semibold rounded-full ${getStatusColor(selectedMerchant.status)}`}>
                  {selectedMerchant.status}
                </span>
              </div>
              
              <div>
                <label className="text-sm font-medium text-gray-500">Created</label>
                <p className="text-gray-900">{format(new Date(selectedMerchant.created_at), 'PPpp')}</p>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Merchant Document Review Modal */}
      {showDocumentsModal && selectedMerchant && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto p-6 shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900">Business Document Review</h3>
                <p className="text-sm text-gray-600 mt-1">
                  Reviewing documents for: <span className="font-medium text-blue-600">{selectedMerchant.business_name}</span>
                </p>
              </div>
              <button
                onClick={() => setShowDocumentsModal(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            {/* Document Status Overview */}
            <div className="bg-gradient-to-r from-green-50 to-emerald-50 rounded-lg p-4 mb-6 border border-green-200">
              <div className="flex items-center justify-between mb-3">
                <h4 className="font-semibold text-green-900">Business Application Status</h4>
                <span className="px-3 py-1 text-sm font-medium rounded-full bg-yellow-100 text-yellow-800">
                  Pending Business Review
                </span>
              </div>
              <div className="grid grid-cols-3 gap-4 text-sm">
                <div className="text-center">
                  <div className="text-lg font-bold text-green-600">4</div>
                  <div className="text-gray-600">Required Documents</div>
                </div>
                <div className="text-center">
                  <div className="text-lg font-bold text-blue-600">3</div>
                  <div className="text-gray-600">Submitted</div>
                </div>
                <div className="text-center">
                  <div className="text-lg font-bold text-red-600">1</div>
                  <div className="text-gray-600">Missing</div>
                </div>
              </div>
            </div>

            {/* Business Information Summary */}
            <div className="bg-gray-50 rounded-lg p-4 mb-6">
              <h4 className="font-semibold text-gray-900 mb-3">Business Information</h4>
              <div className="grid grid-cols-2 gap-4 text-sm">
                <div><span className="font-medium">Business Type:</span> {selectedMerchant.business_type}</div>
                <div><span className="font-medium">Contact Email:</span> {selectedMerchant.email}</div>
                <div><span className="font-medium">Phone Number:</span> {selectedMerchant.contact_number || selectedMerchant.phone_number || 'Not provided'}</div>
                <div><span className="font-medium">GCash Number:</span> {selectedMerchant.gcash_number || 'Not provided'}</div>
                <div><span className="font-medium">Business Address:</span> {selectedMerchant.address}</div>
                <div><span className="font-medium">MCODE:</span> {selectedMerchant.mcode || 'Not assigned'}</div>
                <div><span className="font-medium">BHCODE:</span> {selectedMerchant.bhcode || 'Not assigned'}</div>
                <div>
                  <span className="font-medium">Location Status:</span> {
                    selectedMerchant.location?.validation_status === 'valid' ?
                    <span className="text-green-600">✓ Verified</span> :
                    <span className="text-yellow-600">⚠ Pending</span>
                  }
                </div>
              </div>
              {selectedMerchant.location?.coordinates && (
                <div className="mt-3 pt-3 border-t border-gray-200">
                  <div className="grid grid-cols-2 gap-4 text-sm">
                    <div><span className="font-medium">Coordinates:</span> {selectedMerchant.location.coordinates.lat.toFixed(6)}, {selectedMerchant.location.coordinates.lng.toFixed(6)}</div>
                    <div><span className="font-medium">Plus Code:</span> {selectedMerchant.location.plus_code || 'Not available'}</div>
                  </div>
                </div>
              )}
            </div>

            {/* Required Business Documents List */}
            <div className="space-y-4">
              <h4 className="font-semibold text-gray-900 mb-4">Required Business Documents</h4>
              
              {(() => {
                // Get actual documents from merchant data
                const merchantDocs = selectedMerchant.documents || []

                // Map document types to display information
                const documentInfo = [
                  {
                    type: "dti",
                    name: "DTI Certificate",
                    description: "Department of Trade and Industry business registration",
                    required: true,
                    category: "business_license"
                  },
                  {
                    type: "business_permit",
                    name: "Mayor's Permit",
                    description: "Local government business operating permit",
                    required: false,
                    category: "business_license"
                  },
                  {
                    type: "logo",
                    name: "Business Logo",
                    description: "High-resolution business logo for app display",
                    required: false,
                    category: "branding"
                  },
                  {
                    type: "gcash_qr",
                    name: "GCash QR Code",
                    description: "GCash payment QR code for customer payments",
                    required: false,
                    category: "payment"
                  }
                ]

                // Combine document info with actual data
                return documentInfo.map(info => {
                  const doc = merchantDocs.find((d: any) => d.document_type === info.type)
                  return {
                    ...info,
                    submitted: !!doc,
                    status: doc ? doc.verification_status : "missing",
                    uploadDate: doc ? new Date(doc.verified_at || Date.now()).toLocaleDateString() : null,
                    fileUrl: doc?.file_url,
                    notes: doc?.rejection_reason ||
                           (doc?.verification_status === "approved" ? "Document verified" :
                            doc?.verification_status === "pending" ? "Awaiting verification" :
                            "Document not uploaded")
                  }
                })
              })().map((doc, index) => (
                <div key={index} className="border border-gray-200 rounded-lg p-4 hover:bg-gray-50 transition-colors">
                  <div className="flex items-center justify-between mb-3">
                    <div className="flex items-center space-x-3">
                      <div className={`w-3 h-3 rounded-full ${
                        doc.status === 'approved' ? 'bg-green-500' :
                        doc.status === 'pending' ? 'bg-yellow-500' :
                        'bg-red-500'
                      }`}></div>
                      <div>
                        <h5 className="font-medium text-gray-900">{doc.name}</h5>
                        <p className="text-sm text-gray-600">{doc.description}</p>
                      </div>
                      {doc.required && (
                        <span className="px-2 py-1 text-xs bg-red-100 text-red-700 rounded-full">Required</span>
                      )}
                    </div>
                    <div className="flex items-center space-x-2">
                      <span className={`px-2 py-1 text-xs rounded-full ${
                        doc.category === 'business_license' ? 'bg-blue-100 text-blue-700' :
                        doc.category === 'branding' ? 'bg-purple-100 text-purple-700' :
                        'bg-green-100 text-green-700'
                      }`}>
                        {doc.category === 'business_license' ? 'License' :
                         doc.category === 'branding' ? 'Branding' : 'Payment'}
                      </span>
                      {doc.status === 'approved' && (
                        <span className="px-2 py-1 text-xs bg-green-100 text-green-700 rounded-full">Approved</span>
                      )}
                      {doc.status === 'pending' && (
                        <span className="px-2 py-1 text-xs bg-yellow-100 text-yellow-700 rounded-full">Pending</span>
                      )}
                      {doc.status === 'missing' && (
                        <span className="px-2 py-1 text-xs bg-red-100 text-red-700 rounded-full">Missing</span>
                      )}
                    </div>
                  </div>
                  
                  <div className="grid grid-cols-3 gap-4 text-sm text-gray-600 mb-3">
                    <div>
                      <span className="font-medium">Status:</span> {
                        doc.status === 'approved' ? 'Verified & Approved' :
                        doc.status === 'pending' ? 'Under Review' :
                        'Not Submitted'
                      }
                    </div>
                    <div>
                      <span className="font-medium">Uploaded:</span> {doc.uploadDate || 'Not uploaded'}
                    </div>
                    <div>
                      <span className="font-medium">Notes:</span> {doc.notes}
                    </div>
                  </div>

                  {doc.submitted && (
                    <div className="flex items-center space-x-3">
                      <button className="px-3 py-1 text-xs bg-blue-100 text-blue-700 hover:bg-blue-200 rounded-md transition-colors">
                        View Document
                      </button>
                      <button className="px-3 py-1 text-xs bg-gray-100 text-gray-700 hover:bg-gray-200 rounded-md transition-colors">
                        Download
                      </button>
                      {doc.status === 'pending' && (
                        <>
                          <button className="px-3 py-1 text-xs bg-green-100 text-green-700 hover:bg-green-200 rounded-md transition-colors">
                            Approve
                          </button>
                          <button className="px-3 py-1 text-xs bg-red-100 text-red-700 hover:bg-red-200 rounded-md transition-colors">
                            Reject
                          </button>
                        </>
                      )}
                      {doc.status === 'approved' && (
                        <button className="px-3 py-1 text-xs bg-gray-100 text-gray-700 hover:bg-gray-200 rounded-md transition-colors">
                          Revoke Approval
                        </button>
                      )}
                    </div>
                  )}
                </div>
              ))}
            </div>

            {/* Business Verification Notes */}
            <div className="mt-6 p-4 bg-yellow-50 border border-yellow-200 rounded-lg">
              <h5 className="font-medium text-yellow-800 mb-2">Verification Requirements</h5>
              <ul className="text-sm text-yellow-700 space-y-1">
                <li>• DTI Certificate must be current and valid</li>
                <li>• Mayor's Permit should match business address</li>
                <li>• GCash QR Code will be verified with test transaction</li>
                <li>• Business Logo must be clear and professional</li>
              </ul>
            </div>

            {/* Action Buttons */}
            <div className="flex justify-between items-center mt-8 pt-6 border-t border-gray-200">
              <div className="flex items-center space-x-4">
                <button className="px-4 py-2 text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors">
                  Send Message to Merchant
                </button>
                <button className="px-4 py-2 text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors">
                  Request Missing Documents
                </button>
                <button className="px-4 py-2 text-blue-700 bg-blue-100 hover:bg-blue-200 rounded-lg transition-colors">
                  Schedule Business Visit
                </button>
              </div>
              <div className="flex items-center space-x-3">
                <button
                  onClick={() => setShowDocumentsModal(false)}
                  className="px-4 py-2 text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors"
                >
                  Close
                </button>
                <button className="px-4 py-2 text-red-700 bg-red-100 hover:bg-red-200 rounded-lg transition-colors">
                  Reject Application
                </button>
                <button className="px-4 py-2 bg-green-600 text-white hover:bg-green-700 rounded-lg transition-colors">
                  Approve Business
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Portal-based Dropdown Menu */}
      {openDropdown && selectedMerchantForDropdown && typeof window !== 'undefined' && createPortal(
        <div
          data-dropdown-content="true"
          className="fixed w-56 enhanced-dropdown rounded-xl z-[9999] py-2"
          style={{
            top: `${dropdownCoords[openDropdown]?.top || 0}px`,
            left: `${dropdownCoords[openDropdown]?.left || 0}px`,
          }}
        >
          {/* View Details */}
          <button
            onClick={() => {
              openDetailsModal(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-blue-600 hover:bg-blue-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-blue-100 mr-3 group-hover:bg-blue-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
              </svg>
            </div>
            <span>View Details</span>
          </button>

          {/* Edit Details */}
          <button
            onClick={() => {
              openEditModal(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-green-600 hover:bg-green-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-green-100 mr-3 group-hover:bg-green-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
              </svg>
            </div>
            <span>Edit Details</span>
          </button>

          {/* Change Status */}
          <button
            onClick={() => {
              handleStatusChangeClick(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-orange-600 hover:bg-orange-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-orange-100 mr-3 group-hover:bg-orange-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <span>Change Status</span>
          </button>

          {/* View Location */}
          <button
            onClick={() => {
              handleViewLocationClick(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-indigo-600 hover:bg-indigo-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-indigo-100 mr-3 group-hover:bg-indigo-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
              </svg>
            </div>
            <span>View Location</span>
          </button>

          {/* View History */}
          <button
            onClick={() => {
              handleViewHistoryClick(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-purple-600 hover:bg-purple-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-purple-100 mr-3 group-hover:bg-purple-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <span>View History</span>
          </button>

          {/* Adjust Commission */}
          <button
            onClick={() => {
              handleCommissionChangeClick(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-yellow-600 hover:bg-yellow-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-yellow-100 mr-3 group-hover:bg-yellow-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 8c-1.657 0-3 .895-3 2s1.343 2 3 2 3 .895 3 2-1.343 2-3 2m0-8c1.11 0 2.08.402 2.599 1M12 8V7m0 1v8m0 0v1m0-1c-1.11 0-2.08-.402-2.599-1M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <span>Adjust Commission</span>
          </button>


          {/* Status-conditional actions */}
          {selectedMerchantForDropdown.status === 'pending' && (
            <>
              <div className="border-t border-gray-100 my-2"></div>

              {/* View Documents */}
              <button
                onClick={() => {
                  setSelectedMerchant(selectedMerchantForDropdown)
                  setShowDocumentsModal(true)
                  setOpenDropdown(null)
                }}
                className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-purple-600 hover:bg-purple-50 group"
              >
                <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-purple-100 mr-3 group-hover:bg-purple-200 transition-colors">
                  <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                  </svg>
                </div>
                <span>View Documents</span>
              </button>


            </>
          )}

          {/* Delete - Always at bottom */}
          <div className="border-t border-gray-100 my-2"></div>
          <button
            onClick={() => {
              handleDeleteClick(selectedMerchantForDropdown)
              setOpenDropdown(null)
            }}
            className="enhanced-dropdown-item flex items-center w-full px-4 py-3 text-sm font-medium text-red-600 hover:bg-red-50 group"
          >
            <div className="flex items-center justify-center w-8 h-8 rounded-lg bg-red-100 mr-3 group-hover:bg-red-200 transition-colors">
              <svg className="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
              </svg>
            </div>
            <span>Delete Merchant</span>
          </button>
        </div>,
        document.body
      )}

      {/* Map Visualization Modal */}
      {showMapVisualization && selectedMerchantForLocation && (
        <MapVisualization
          businessHub={{
            id: selectedMerchantForLocation.id,
            name: selectedMerchantForLocation.business_name,
            bhcode: selectedMerchantForLocation.bhcode,
            municipality: selectedMerchantForLocation.municipality,
            province: selectedMerchantForLocation.province,
            manager_name: selectedMerchantForLocation.users?.full_name || 'N/A',
            location: selectedMerchantForLocation.location,
            coordinates: selectedMerchantForLocation.coordinates ? {
              lat: selectedMerchantForLocation.coordinates.latitude,
              lng: selectedMerchantForLocation.coordinates.longitude
            } : null,
            users: selectedMerchantForLocation.users ? {
              status: selectedMerchantForLocation.status,
              phone_number: selectedMerchantForLocation.users.phone_number,
              email: selectedMerchantForLocation.users.email
            } : undefined
          } as any}
          isOpen={showMapVisualization}
          onClose={() => {
            setShowMapVisualization(false)
            setSelectedMerchantForLocation(null)
          }}
          mode="single"
          title={`Location - ${selectedMerchantForLocation.business_name}`}
        />
      )}

      {/* Audit History Modal */}
      {showAuditModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-4xl w-full max-h-screen overflow-y-auto p-6">
            <div className="flex items-center justify-between mb-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900">Audit History</h3>
                <p className="text-sm text-gray-600 mt-1">
                  History for: <span className="font-medium text-blue-600">{auditEntityName}</span>
                </p>
              </div>
              <button
                onClick={() => setShowAuditModal(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            <AuditHistory
              entityType="merchant"
              entityId={auditEntityId}
              showFilters={true}
              compact={false}
            />
          </div>
        </div>
      )}


      {/* Commission Change Modal */}
      {showCommissionModal && selectedMerchantForCommission && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-md w-full max-h-[90vh] overflow-y-auto p-6 shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900">Adjust Commission Rate</h3>
                <p className="text-sm text-gray-600 mt-1">
                  Updating commission for: <span className="font-medium text-blue-600">{selectedMerchantForCommission.business_name}</span>
                </p>
              </div>
              <button
                onClick={() => setShowCommissionModal(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            <div className="space-y-4">
              {/* Current Commission Display */}
              <div className="bg-gray-50 rounded-lg p-3">
                <div className="text-sm text-gray-600">Current Commission Rate</div>
                <div className="text-2xl font-semibold text-gray-900 mt-1">
                  {selectedMerchantForCommission.commission_rate}%
                </div>
              </div>

              {/* New Commission Rate */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  New Commission Rate (%)
                </label>
                <input
                  type="number"
                  value={newCommissionRate}
                  onChange={(e) => setNewCommissionRate(parseFloat(e.target.value))}
                  min="0"
                  max="30"
                  step="0.1"
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
                  placeholder="Enter new commission rate"
                />
                <div className="text-xs text-gray-500 mt-1">
                  Standard rate is 5%. Range: 0% - 30%
                </div>
              </div>

              {/* Commission Change Reason */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Reason for Commission Change
                </label>
                <textarea
                  value={commissionChangeReason}
                  onChange={(e) => setCommissionChangeReason(e.target.value)}
                  rows={3}
                  placeholder="Please provide a reason for this commission change..."
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
                />
              </div>

              {/* Quick Reasons */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Quick Reasons (optional)
                </label>
                <div className="grid grid-cols-1 gap-2">
                  {[
                    'Performance bonus - high sales volume',
                    'New merchant incentive',
                    'Territory adjustment',
                    'Special promotion period',
                    'Quality performance reward',
                    'Administrative correction'
                  ].map((template, index) => (
                    <button
                      key={index}
                      onClick={() => setCommissionChangeReason(template)}
                      className="text-left text-sm text-gray-600 hover:text-blue-600 hover:bg-blue-50 px-2 py-1 rounded transition-colors"
                    >
                      {template}
                    </button>
                  ))}
                </div>
              </div>

              {/* Impact Display */}
              {newCommissionRate !== selectedMerchantForCommission.commission_rate && (
                <div className="bg-blue-50 border border-blue-200 rounded-lg p-3">
                  <div className="text-sm font-medium text-blue-900">
                    Impact Analysis
                  </div>
                  <div className="text-sm text-blue-700 mt-1">
                    Change: {selectedMerchantForCommission.commission_rate}% → {newCommissionRate}%
                    {newCommissionRate > selectedMerchantForCommission.commission_rate ? (
                      <span className="text-red-600"> (Higher cost)</span>
                    ) : (
                      <span className="text-green-600"> (Lower cost)</span>
                    )}
                  </div>
                </div>
              )}
            </div>

            {/* Action Buttons */}
            <div className="flex space-x-3 mt-6">
              <button
                onClick={() => setShowCommissionModal(false)}
                className="flex-1 bg-gray-100 text-gray-700 py-3 rounded-lg font-medium hover:bg-gray-200 transition-colors"
              >
                Cancel
              </button>
              <button
                onClick={async () => {
                  if (!selectedMerchantForCommission || !commissionChangeReason.trim()) {
                    toast.error('Please provide a reason for the commission change')
                    return
                  }

                  try {
                    // Update commission rate with audit logging
                    await merchantService.updateCommissionRate(
                      selectedMerchantForCommission.id,
                      newCommissionRate,
                      commissionChangeReason,
                      'admin-1' // TODO: Get from auth context
                    )

                    toast.success(`Commission rate updated to ${newCommissionRate}%`)
                    setShowCommissionModal(false)

                    // Refresh merchants list
                    await fetchMerchants()
                    await fetchStatistics()

                  } catch (err: any) {
                    console.error('Error updating commission:', err)
                    toast.error(err.message || 'Failed to update commission rate')
                  }
                }}
                disabled={!commissionChangeReason.trim() || newCommissionRate === selectedMerchantForCommission.commission_rate}
                className="flex-1 bg-blue-600 text-white py-3 rounded-lg font-medium hover:bg-blue-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Update Commission
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Status Change Modal */}
      {showStatusModal && selectedMerchantForStatus && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-[9998]">
          <div className="bg-white rounded-xl max-w-md w-full max-h-[90vh] overflow-y-auto p-6 shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <div>
                <h3 className="text-lg font-semibold text-gray-900">Change Status</h3>
                <p className="text-sm text-gray-600 mt-1">
                  Updating status for: <span className="font-medium text-blue-600">{selectedMerchantForStatus.business_name}</span>
                </p>
              </div>
              <button
                onClick={() => setShowStatusModal(false)}
                className="text-gray-400 hover:text-gray-600"
              >
                <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>

            <div className="space-y-4">
              {/* Current Status Display */}
              <div className="bg-gray-50 rounded-lg p-3">
                <div className="text-sm text-gray-600">Current Status</div>
                <div className={`inline-flex px-3 py-1 rounded-full text-sm font-medium mt-1 ${getStatusColor(selectedMerchantForStatus.status)}`}>
                  {selectedMerchantForStatus.status}
                </div>
              </div>

              {/* New Status Selection */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  New Status
                </label>
                <select
                  value={newStatus}
                  onChange={(e) => setNewStatus(e.target.value)}
                  disabled={statusLoading}
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 disabled:opacity-50"
                >
                  <option value="pending">Pending</option>
                  <option value="active">Active (Approved)</option>
                  <option value="rejected">Rejected</option>
                  <option value="inactive">Inactive</option>
                  <option value="suspended">Suspended</option>
                </select>
              </div>

              {/* Status Change Reason */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Reason for Status Change
                </label>
                <textarea
                  value={statusChangeReason}
                  onChange={(e) => setStatusChangeReason(e.target.value)}
                  disabled={statusLoading}
                  rows={3}
                  placeholder="Please provide a reason for this status change..."
                  className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 disabled:opacity-50"
                />
              </div>

              {/* Status Templates */}
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Quick Reasons (optional)
                </label>
                <div className="grid grid-cols-1 gap-2">
                  {(() => {
                    const templates = {
                      active: ['Business verification completed', 'All documents approved', 'Manual override - approved'],
                      suspended: ['Policy violation', 'Customer complaints', 'Document issues', 'Quality concerns'],
                      inactive: ['Business closure', 'Document expired', 'Non-compliance'],
                      pending: ['Additional documentation required', 'Under review', 'Awaiting verification']
                    }
                    return (templates[newStatus as keyof typeof templates] || []).map((template, index) => (
                      <button
                        key={index}
                        onClick={() => setStatusChangeReason(template)}
                        disabled={statusLoading}
                        className="text-left text-sm text-gray-600 hover:text-blue-600 hover:bg-blue-50 px-2 py-1 rounded transition-colors disabled:opacity-50"
                      >
                        {template}
                      </button>
                    ))
                  })()}
                </div>
              </div>

              {/* Error Display */}
              {statusError && (
                <div className="bg-red-50 border border-red-200 text-red-700 px-3 py-2 rounded-lg text-sm">
                  {statusError}
                </div>
              )}

              {/* Success Display */}
              {statusSuccess && (
                <div className="bg-green-50 border border-green-200 text-green-700 px-3 py-2 rounded-lg text-sm">
                  {statusSuccess}
                </div>
              )}
            </div>

            {/* Action Buttons */}
            <div className="flex space-x-3 mt-6">
              <button
                onClick={() => setShowStatusModal(false)}
                disabled={statusLoading}
                className="flex-1 bg-gray-100 text-gray-700 py-3 rounded-lg font-medium hover:bg-gray-200 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Cancel
              </button>
              <button
                onClick={async () => {
                  if (!selectedMerchantForStatus || !statusChangeReason.trim()) {
                    setStatusError('Please provide a reason for the status change')
                    return
                  }

                  try {
                    setStatusLoading(true)
                    setStatusError(null)

                    // Update merchant status with audit logging
                    await merchantService.updateMerchantStatus(
                      selectedMerchantForStatus.id,
                      newStatus as any,
                      statusChangeReason,
                      'admin-1' // TODO: Get from auth context
                    )

                    setStatusSuccess(`Status updated to ${newStatus}`)

                    // Refresh merchants list
                    await fetchMerchants()
                    await fetchStatistics()

                    // Close modal after delay
                    setTimeout(() => {
                      setShowStatusModal(false)
                      setStatusSuccess(null)
                    }, 2000)

                  } catch (err: any) {
                    console.error('Error updating status:', err)
                    setStatusError(err.message || 'Failed to update status')
                  } finally {
                    setStatusLoading(false)
                  }
                }}
                disabled={statusLoading || !statusChangeReason.trim()}
                className="flex-1 bg-blue-600 text-white py-3 rounded-lg font-medium hover:bg-blue-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {statusLoading ? 'Updating...' : 'Update Status'}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Confirmation Modal */}
      {showDeleteModal && merchantToDelete && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center z-[9998] p-4">
          <div className="bg-white rounded-3xl p-8 max-w-md w-full shadow-2xl border border-gray-100 transform animate-in">
            <div className="flex justify-between items-start mb-6">
              <div className="flex items-center space-x-4">
                <div className="p-3 bg-red-50 rounded-xl">
                  <svg className="w-8 h-8 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                  </svg>
                </div>
                <div>
                  <h2 className="text-2xl font-bold text-gray-900">Delete Merchant</h2>
                  <p className="text-gray-600 mt-1">This action cannot be undone</p>
                </div>
              </div>
              <button
                onClick={handleDeleteCancel}
                disabled={isDeleting}
                className="text-gray-400 hover:text-gray-600 text-2xl hover:bg-gray-100 w-10 h-10 rounded-full flex items-center justify-center transition-colors disabled:opacity-50"
              >
                ×
              </button>
            </div>

            {/* Merchant Information */}
            <div className="bg-gray-50 rounded-xl p-4 mb-6">
              <div className="space-y-2">
                <div className="flex justify-between items-center">
                  <span className="text-sm font-medium text-gray-600">Business Name:</span>
                  <span className="text-sm font-semibold text-gray-900">{merchantToDelete.business_name}</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-sm font-medium text-gray-600">MCODE:</span>
                  <span className="text-sm font-mono bg-gray-200 px-2 py-1 rounded text-gray-900">{merchantToDelete.mcode || 'N/A'}</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-sm font-medium text-gray-600">Location:</span>
                  <span className="text-sm text-gray-900">{merchantToDelete.municipality}, {merchantToDelete.province}</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-sm font-medium text-gray-600">Email:</span>
                  <span className="text-sm text-gray-900">{merchantToDelete.email}</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-sm font-medium text-gray-600">Status:</span>
                  <span className={`text-sm px-2 py-1 rounded-full ${getStatusColor(merchantToDelete.status)}`}>
                    {merchantToDelete.status}
                  </span>
                </div>
              </div>
            </div>

            {/* Warning Message */}
            <div className="bg-red-50 border border-red-200 rounded-xl p-4 mb-6">
              <div className="flex items-start space-x-3">
                <svg className="w-5 h-5 text-red-600 mt-0.5 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                </svg>
                <div>
                  <h4 className="text-sm font-semibold text-red-800 mb-1">Warning: Permanent Deletion</h4>
                  <ul className="text-sm text-red-700 space-y-1">
                    <li>• This merchant will be permanently deleted</li>
                    <li>• All menu items and order history will be preserved</li>
                    <li>• Document files and account data will be removed</li>
                    <li>• This action cannot be reversed</li>
                  </ul>
                </div>
              </div>
            </div>

            {/* Error Message */}
            {deleteError && (
              <div className="bg-red-50 border border-red-200 rounded-lg p-3 mb-6">
                <p className="text-sm text-red-600">{deleteError}</p>
              </div>
            )}

            {/* Name Confirmation */}
            <div className="mb-6">
              <label className="block text-sm font-semibold text-gray-900 mb-2">
                Type <span className="font-bold text-red-600">"{merchantToDelete.business_name}"</span> to confirm deletion:
              </label>
              <input
                type="text"
                value={deleteConfirmationName}
                onChange={(e) => setDeleteConfirmationName(e.target.value)}
                placeholder={merchantToDelete.business_name}
                disabled={isDeleting}
                className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:ring-2 focus:ring-red-500 focus:border-transparent transition-all duration-300 text-gray-900 placeholder-gray-400 disabled:opacity-50"
              />
            </div>

            {/* Action Buttons */}
            <div className="flex space-x-4">
              <button
                onClick={handleDeleteCancel}
                disabled={isDeleting}
                className="flex-1 bg-gray-100 text-gray-700 py-3 rounded-xl font-semibold hover:bg-gray-200 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
              >
                Cancel
              </button>
              <button
                onClick={handleDeleteConfirm}
                disabled={isDeleting || deleteConfirmationName !== merchantToDelete.business_name}
                className="flex-1 bg-red-600 text-white py-3 rounded-xl font-semibold hover:bg-red-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center"
              >
                {isDeleting ? (
                  <>
                    <svg className="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                      <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                      <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                    </svg>
                    Deleting...
                  </>
                ) : (
                  'Delete Merchant'
                )}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}