Locales = Locales or {}
Locales['en'] = {
    -- General
    ['currency'] = '$',
    ['system_title'] = 'Storage System',
    
    -- Main Menu Options
    ['main_menu_title'] = 'Storage System',
    ['rent_new_storage'] = 'Rent New Storage',
    ['rent_new_storage_desc'] = 'Rent a new locker',
    ['open_storage'] = 'Open Storage',
    ['open_storage_desc'] = 'Open an existing storage with number and password',
    ['manage_storages'] = 'Manage My Storages',
    ['manage_storages_desc'] = 'Manage your own storages',
    
    -- Storage Size
    ['select_size'] = 'Select Storage Size',
    ['small_storage'] = 'Small Storage (%s Slots, %skg)',
    ['medium_storage'] = 'Medium Storage (%s Slots, %skg)',
    ['large_storage'] = 'Large Storage (%s Slots, %skg)',
    ['xlarge_storage'] = 'Extra Large Storage (%s Slots, %skg)',
    ['price_per_week'] = 'Cost per week: %s%s',
    
    -- Rental Period
    ['select_weeks'] = 'Select Rental Period',
    ['weeks_label'] = 'Number of weeks (1-%s)',
    ['weeks_description'] = 'How many weeks do you want to pay in advance?',
    ['invalid_weeks'] = 'Invalid number of weeks!',
    
    -- Password
    ['set_password'] = 'Set Password',
    ['password_label'] = 'Password',
    ['password_description'] = 'Choose a secure password for your storage',
    ['password_confirm'] = 'Confirm Password',
    ['password_confirm_desc'] = 'Enter your password again',
    ['passwords_dont_match'] = 'Passwords do not match!',
    ['old_password'] = 'Old Password',
    ['old_password_desc'] = 'Enter your current password',
    ['new_password'] = 'New Password',
    ['new_password_desc'] = 'Choose a new password',
    ['new_password_confirm'] = 'Confirm New Password',
    ['new_password_confirm_desc'] = 'Enter your new password again',
    ['new_passwords_dont_match'] = 'New passwords do not match!',
    ['wrong_old_password'] = 'Old password is incorrect',
    ['password_changed'] = 'Password successfully changed',
    
    -- Open Storage
    ['open_storage_title'] = 'Open Storage',
    ['storage_number'] = 'Locker Number',
    ['storage_number_desc'] = 'Enter the 6-digit locker number',
    ['password'] = 'Password',
    ['password_desc'] = 'Enter the password',
    ['storage_opened'] = 'Storage opened',
    ['storage_info'] = 'Owner: %s | Size: %s',
    ['wrong_password'] = 'Wrong password',
    ['storage_not_found'] = 'Locker not found',
    ['rent_expired'] = 'The rent for this storage has expired',
    
    -- Create Storage
    ['invalid_data'] = 'Invalid data',
    ['invalid_storage_size'] = 'Invalid storage size',
    ['not_enough_money'] = 'You do not have enough cash! Required: %s%s',
    ['storage_created'] = 'Storage successfully created! Your locker number: %s',
    ['storage_creation_failed'] = 'Error creating storage',
    
    -- Extend Rent
    ['extend_rent'] = 'Extend Rent',
    ['extend_rent_desc'] = 'Cost: %s%s per week',
    ['extend_rent_title'] = 'Extend Rent',
    ['extend_weeks_label'] = 'Number of Weeks',
    ['extend_weeks_desc'] = 'Cost: %s%s per week',
    ['max_weeks_exceeded'] = 'You can pay a maximum of %s weeks in advance',
    ['rent_extended'] = 'Rent successfully extended by %s week(s)',
    ['not_owner'] = 'Storage not found or you are not the owner',
    
    -- Change Password
    ['change_password'] = 'Change Password',
    ['change_password_desc'] = 'Change the password for this storage',
    ['change_password_title'] = 'Change Password',
    
    -- Anonymization
    ['anonymize'] = 'Anonymize / De-anonymize',
    ['anonymize_desc'] = 'Status: %s\nCost: %s%s',
    ['anonymize_title'] = 'Anonymize Storage',
    ['anonymize_content'] = 'Do you want to anonymize your storage?\n\nCost: %s%s\nCooldown: %s hours',
    ['anonymized'] = 'Anonymized',
    ['visible'] = 'Visible',
    ['storage_anonymized'] = 'Storage has been anonymized',
    ['storage_deanonymized'] = 'Anonymization has been removed',
    ['deanonymize'] = 'De-anonymize',
    ['anonymize_cooldown'] = 'You have to wait %s more hour(s)',
    ['cooldown_active'] = 'Cooldown active',
    ['hidden_name'] = '███████',
    
    -- My Storages
    ['my_storages'] = 'My Storages',
    ['no_storages'] = 'You do not own any storages!',
    ['storage_details'] = 'Storage #%s',
    ['storage_location'] = 'Location: %s | Size: %s\nOwner: %s\nRent until: %s',
    ['unknown_location'] = 'Unknown',
    ['storage_size_not_found'] = 'Error loading storage size',
    
    -- Management Options
    ['owner_options'] = 'Storage Options',
    ['change_password_option'] = 'Change Password',
    ['change_password_option_desc'] = 'Change the password for this storage',
    ['anonymize_option'] = 'Anonymize Storage',
    ['anonymize_option_desc'] = 'Cost: %s%s (Cooldown: %sh)',
    
    -- Locations
    ['sandy_shores'] = 'Sandy Shores Storage',
    ['paleto_bay'] = 'Paleto Bay Storage',
    ['la_mesa'] = 'La Mesa Storage',
    ['vespucci_beach'] = 'Vespucci Beach Storage',
    
    -- Target
    ['target_label'] = 'Manage Storage',
    
    -- Errors
    ['player_not_found'] = 'Player not found',
    
    -- Size Names
    ['size_small'] = 'Small',
    ['size_medium'] = 'Medium',
    ['size_large'] = 'Large',
    ['size_xlarge'] = 'Extra Large',
    
    -- Authority Access
    ['authority_access_title'] = 'Authority Access to Your Storage',
    ['authority_access_message'] = '%s (%s) accessed your storage #%s at %s!',
    ['authority_menu'] = 'Authority Functions',
    ['authority_menu_desc'] = 'Access to advanced authority functions',
    ['authority_list_all'] = 'Show All Storages',
    ['authority_list_all_desc'] = 'Show all non-anonymized storages',
    ['no_storages_found'] = 'No storages found',
    ['authority_storage_info'] = 'Size: %s | Location: %s',
    ['storage_locked_info'] = 'Locked by: %s',
    ['owner'] = 'Owner',
    ['size'] = 'Size',
    ['location'] = 'Location',
    ['status'] = 'Status',
    ['locked'] = 'Locked',
    ['unlocked'] = 'Unlocked',
    ['authority_storage_list'] = 'Storage Overview',
    ['authority_open_storage'] = 'Open Storage',
    ['authority_open_storage_desc'] = 'Open this storage for inspection',
    ['authority_lock_storage'] = 'Lock Storage',
    ['authority_lock_storage_desc'] = 'Lock this storage for normal users',
    ['authority_unlock_storage'] = 'Unlock Storage',
    ['authority_unlock_storage_desc'] = 'Release this storage again',
    ['authority_lock_reason_title'] = 'Specify Lock Reason',
    ['authority_lock_reason_label'] = 'Reason for Lock',
    ['authority_lock_reason_desc'] = 'Please provide a reason for locking',
    ['authority_storage_actions_title'] = 'Actions for Storage #%s',
    ['storage_is_locked'] = 'This storage is locked',
    ['no_permission'] = 'You do not have permission for this action',
    ['storage_locked_success'] = 'Storage successfully locked',
    ['storage_unlocked_success'] = 'Storage successfully unlocked',
    
    -- Billing System (Status System)
    ['expired_days'] = 'Expired for %s day(s)',
    ['expired_hours'] = 'Expired for %s hour(s)',
    ['expired_recently'] = 'Just expired',
    
    -- Billing System (Status System)
    ['storage_locked_overdue'] = 'This storage is locked due to overdue payment!',
    ['storage_locked_pay_first'] = 'This storage is locked! Please pay the overdue bill + late fee first.',
    ['storage_inactive'] = 'This storage is inactive and can no longer be opened.',
    ['no_overdue_bill'] = 'No overdue bill available.',
    ['overdue_paid'] = 'Overdue bill paid! Total: %s%s (incl. late fee: %s%s)',
    ['storage_status_overdue'] = 'Overdue',
    ['storage_status_locked'] = 'Locked',
    ['storage_status_inactive'] = 'Inactive',
    ['overdue_bill'] = 'Pay Overdue Bill',
    ['overdue_bill_desc'] = 'Pay the overdue bill + late fee (%s%s)',
    ['overdue_warning'] = 'WARNING: Your storage #%s is overdue! Pay within the next %s days, otherwise it will be locked.',
    ['overdue_cost_info'] = 'Cost: %s%s (incl. late fee: %s%s)',
    
    -- Storage Transfer
    ['transfer_menu'] = 'Manage Expired Storages',
    ['transfer_menu_desc'] = 'Manage storages that have not been paid',
    ['expired_storages'] = 'Inactive Storages',
    ['expired_storages_desc'] = 'Storages that have not been paid and are available for lottery',
    ['no_expired_storages'] = 'No inactive storages found',
    ['expired_storage_info'] = 'Size: %s | Location: %s\nExpired for: %s',
    ['transfer_storage'] = 'Transfer Storage',
    ['transfer_storage_desc'] = 'Transfer this storage to a nearby player (lottery)',
    ['transfer_title'] = 'Transfer Storage',
    ['transfer_confirm'] = 'Do you really want to transfer storage #%s?\n\nIt will be randomly assigned to a nearby player.',
    ['no_nearby_players'] = 'No nearby players found (max. %sm)',
    ['transfer_processing'] = 'Drawing storage lottery for nearby players...',
    ['transfer_success'] = 'Storage #%s was successfully transferred to %s',
    ['transfer_failed'] = 'Error transferring storage',
    ['storage_transferred_to_you'] = 'You have been assigned a storage!',
    ['storage_transferred_message'] = 'Storage #%s has been assigned to you. Please enter a new password.',
    ['set_new_password'] = 'Set New Password',
    ['new_password_for_storage'] = 'New Password for Storage #%s',
    ['new_password_label'] = 'Password',
    ['new_password_desc'] = 'Choose a new password for the storage\n\n⭐ You will receive 1 week of rent for free!',
    ['new_password_confirm_label'] = 'Confirm Password',
    ['new_password_confirm_desc'] = 'Enter the password again',
    ['password_set_success'] = 'Password successfully set! Storage #%s now belongs to you.',
    ['password_set_failed'] = 'Error setting password',
}

