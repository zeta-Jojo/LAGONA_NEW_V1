Runtime TypeError


Cannot read properties of undefined (reading 'is_closed')

src/app/components/Merchants.tsx (772:64) @ <unknown>


  770 |                       <span className="font-medium capitalize">{dayLabels[index]}:</span>
  771 |                       <span>
> 772 |                         {selectedMerchant.operating_hours[day].is_closed
      |                                                                ^
  773 |                           ? 'Closed'
  774 |                           : `${selectedMerchant.operating_hours[day].open} - ${selectedMerchant.operating_hours[day].close}`
  775 |                         }
Call Stack
19

Show 14 ignore-listed frame(s)
<unknown>
src/app/components/Merchants.tsx (772:64)
Array.map
<anonymous>
Merchants
src/app/components/Merchants.tsx (768:25)
renderContent
src/app/dashboard/page.tsx (122:16)
Dashboard
src/app/dashboard/page.tsx (255:16)

and if we click edit Runtime TypeError


Cannot read properties of undefined (reading 'is_closed')

src/app/components/Merchants.tsx (606:67) @ <unknown>


  604 |                         <input
  605 |                           type="checkbox"
> 606 |                           checked={!formData.operating_hours[day].is_closed}
      |                                                                   ^
  607 |                           onChange={(e) => setFormData({
  608 |                             ...formData,
  609 |                             operating_hours: {
Call Stack
19

Show 14 ignore-listed frame(s)
<unknown>
src/app/components/Merchants.tsx (606:67)
Array.map
<anonymous>
Merchants
src/app/components/Merchants.tsx (599:27)
renderContent
src/app/dashboard/page.tsx (122:16)
Dashboard
src/app/dashboard/page.tsx (255:16)