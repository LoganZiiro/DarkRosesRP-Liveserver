--[[ 
    Function: planeBoardingCheck
    Purpose: 
    This function is a placeholder that determines whether a player can board the plane 
    based on custom logic provided by the script user. It currently allows everyone to board 
    and automatically executes the payment process when access is granted.

    Parameters:
        - TripName (string): The name of the trip or flight, provided as context.
        - price (number): The amount to be charged for boarding the plane.

    Return Value:
        - (boolean): Returns `true` if the player is allowed to board, otherwise `false`.

    Usage: 
    - The function is designed for script users to implement their own boarding conditions.
    - Replace the placeholder `haveAccess = true` with your logic to control access.
        Examples:
        - Require a ticket or passport:
            ```
            local playerHasTicket = checkForTicket(TripName)
            local playerHasPassport = checkForPassport()
            haveAccess = playerHasTicket and playerHasPassport
            ```
        - Add player-specific conditions:
            ```
            haveAccess = isVIPPlayer() or playerHasSufficientReputation()
            ```
    - Customize the `pay(price)` function if additional payment validation or logging is required.

    Example Implementation:
    ```
    function planeBoardingCheck(TripName, price)
        local playerHasTicket = checkForTicket(TripName)
        local playerHasPassport = checkForPassport()

        haveAccess = playerHasTicket and playerHasPassport

        if haveAccess then pay(price) end
        return haveAccess
    end
    ```
]]
function planeBoardingCheck(TripName, price)
    haveAccess = true  -- Placeholder logic, replace with your custom conditions.

    if haveAccess then 
        pay(price) 
        TriggerEvent('enyo-aitransport:Notify', Config.language.you_paid .. price, "plane")
    end 
    return haveAccess  -- Return the boarding decision.
end

RegisterNetEvent('enyo-aitransport:Notify')
AddEventHandler('enyo-aitransport:Notify', function(msg, method)
    local logos = {
        taxi = "CHAR_TAXI",
        bus = "CHAR_LS_TOURIST_BOARD",
        plane = "CHAR_BOATSITE2",
        train = "CHAR_MP_FIB_CONTACT"
    }
    local logo = logos[method] or "CHAR_SOCIAL_CLUB"
    
    SetNotificationTextEntry("STRING")
    SetNotificationMessage(logo, logo, false, 1, msg, "")
    DrawNotification(false, true)
end)


