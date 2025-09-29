var appState = Vue.reactive({
    visible: false,
    loading: false,
    shopId: null,
    shop: null,
    error: null
})

function fetchShopData(shopId) {
    appState.loading = true

    return fetch('https://darkroses_shop/darkroses_shop:requestShopData', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify({ shopId: shopId })
    })
        .then(function (response) {
            return response.json()
        })
        .then(function (data) {
            appState.loading = false

            if (!data.success) {
                appState.error = 'Shopdaten konnten nicht geladen werden.'
                return
            }

            appState.shop = data.shop
        })
        .catch(function (err) {
            appState.loading = false
            console.error(err)
            appState.error = 'Unbekannter Fehler beim Laden.'
        })
}

function postNui(eventName, payload) {
    if (!payload) {
        payload = {}
    }

    fetch('https://darkroses_shop/' + eventName, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify(payload)
    })
}

var ShopApp = {
    setup: function () {
        var initialState = {
            visible: false,
            loading: false,
            shopId: null,
            shop: null,
            error: null,
            management: false
        }

        function resetState()
        {
            appState.visible = initialState.visible
            appState.loading = initialState.loading
            appState.shopId = initialState.shopId
            appState.shop = initialState.shop
            appState.error = initialState.error
            appState.management = initialState.management
        }

        function closeAndNotify() {
            resetState()
            postNui('darkroses_shop:close')
        }

        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape') {
                resetState()
                postNui('darkroses_shop:escaped')
            }
        })

        function updateListing(slotId, listing) {
            var payload = {
                shopId: appState.shopId,
                slotId: slotId
            }

            if (listing) {
                for (var key in listing) {
                    if (Object.prototype.hasOwnProperty.call(listing, key)) {
                        payload[key] = listing[key]
                    }
                }
            }

            postNui('darkroses_shop:updateListing', payload)
        }

        function claimShop() {
            postNui('darkroses_shop:claimShop', { shopId: appState.shopId })
        }

        function purchaseUpgrade(upgradeId) {
            postNui('darkroses_shop:purchaseUpgrade', {
                shopId: appState.shopId,
                upgradeId: upgradeId
            })
        }

        function withdrawBalance() {
            postNui('darkroses_shop:withdrawBalance', {
                shopId: appState.shopId
            })
        }

        function purchaseItem(slotId, paymentMethod) {
            postNui('darkroses_shop:purchaseItem', {
                shopId: appState.shopId,
                slotId: slotId,
                paymentMethod: paymentMethod
            })
        }

        window.addEventListener('message', function (event) {
            var data = event.data
            if (!data || data.action == null) {
                return
            }

            if (data.action === 'open') {
                appState.visible = true
                appState.shopId = data.shopId
                appState.shop = null
                appState.error = null
                appState.management = data.management || false
                fetchShopData(data.shopId)
            } else if (data.action === 'close') {
                resetState()
            } else if (data.action === 'update') {
                appState.shop = data.shop
            }
        })

        return {
            state: appState,
            handleClose: closeAndNotify,
            updateListing: updateListing,
            claimShop: claimShop,
            purchaseUpgrade: purchaseUpgrade,
            withdrawBalance: withdrawBalance,
            purchaseItem: purchaseItem,
            buildSlotCards: function () {
                var slotCards = []
                var slotCount = parseInt(appState.shop.slots, 10)
                if (isNaN(slotCount) || slotCount < 0) {
                    slotCount = 0
                }

                var offerMap = {}
                if (appState.shop.listings) {
                    if (Array.isArray(appState.shop.listings)) {
                        for (var idx = 0; idx < appState.shop.listings.length; idx++) {
                            var entry = appState.shop.listings[idx]
                            var slotId = (entry && entry.slot) ? entry.slot : (idx + 1)
                            if (slotId) {
                                offerMap[slotId] = entry
                            }
                        }
                    } else {
                        for (var key in appState.shop.listings) {
                            if (Object.prototype.hasOwnProperty.call(appState.shop.listings, key)) {
                                var parsedKey = parseInt(key, 10)
                                var entryKey = appState.shop.listings[key]
                                var slotIdKey = (entryKey && entryKey.slot) ? entryKey.slot : parsedKey
                                offerMap[slotIdKey] = entryKey
                            }
                        }
                    }
                }

                for (var i = 1; i <= slotCount; i++) {
                    var listing = offerMap[i]

                    if (listing) {
                        slotCards.push(
                            Vue.h('div', { 'class': 'slot-card', key: 'slot-' + i }, [
                                Vue.h('div', { 'class': 'slot-item' }, listing.label),
                                Vue.h('div', null, 'Preis: $' + listing.price),
                                Vue.h('div', null, listing.infinite ? 'Stückzahl: ∞' : 'Stückzahl: ' + listing.quantity),
                                Vue.h('div', { 'class': 'slot-actions' }, [
                                    Vue.h('button', {
                                        'class': 'btn',
                                        onClick: (function (slotNumber) {
                                            return function () {
                                                purchaseItem(slotNumber, 'cash')
                                            }
                                        })(i)
                                    }, 'Bar kaufen'),
                                    Vue.h('button', {
                                        'class': 'btn secondary',
                                        onClick: (function (slotNumber) {
                                            return function () {
                                                purchaseItem(slotNumber, 'bank')
                                            }
                                        })(i)
                                    }, 'Karte kaufen')
                                ])
                            ])
                        )
                    } else {
                        var isEmpty = true
                        var slotContent = []
                        
                        if (isEmpty) {
                            slotContent.push(Vue.h('div', { 'class': 'slot-empty' }, 'Slot ' + i + ' leer'))
                            
                            // Zeige "Item hinzufügen" Button nur für Besitzer
                            if (appState.shop.owner) {
                                slotContent.push(
                                    Vue.h('button', {
                                        'class': 'btn secondary',
                                        onClick: (function (slotNumber) {
                                            return function () {
                                                // Sende Shop-ID und Slot-ID
                                                postNui('darkroses_shop:addItem', { 
                                                    shopId: appState.shopId, 
                                                    slotId: slotNumber 
                                                })
                                            }
                                        })(i)
                                    }, 'Item hinzufügen')
                                )
                            }
                        }
                        
                        slotCards.push(
                            Vue.h('div', { 'class': 'slot-card', key: 'slot-' + i }, slotContent)
                        )
                    }
                }

                return slotCards
            },
            isOwner: function () {
                return appState.shop && appState.shop.owner
            },
            shopPrice: function () {
                if (appState.shop && appState.shop.config) {
                    return appState.shop.config.price
                }
                return 0
            },
            buildUpgradeCards: function () {
                var upgradeCards = []
                if (!appState.shop.upgradesAvailable) {
                    return upgradeCards
                }

                for (var upgradeId in appState.shop.upgradesAvailable) {
                    if (Object.prototype.hasOwnProperty.call(appState.shop.upgradesAvailable, upgradeId)) {
                        (function (id) {
                            var upgrade = appState.shop.upgradesAvailable[id]
                            upgradeCards.push(
                                Vue.h('div', { 'class': 'upgrade-card', key: 'upgrade-' + id }, [
                                    Vue.h('h3', null, upgrade.label),
                                    Vue.h('p', null, upgrade.description),
                                    Vue.h('div', null, 'Kosten: $' + upgrade.cost),
                                    Vue.h('button', {
                                        'class': 'btn',
                                        onClick: function () {
                                            postNui('darkroses_shop:purchaseUpgrade', {
                                                shopId: appState.shopId,
                                                upgradeId: id
                                            })
                                        }
                                    }, 'Kaufen')
                                ])
                            )
                        })(upgradeId)
                    }
                }

                return Vue.h('div', { 'class': 'shop-section' }, [
                    Vue.h('h2', null, 'Upgrades'),
                    Vue.h('div', { 'class': 'upgrade-list' }, upgradeCards)
                ])
            }
        }
    },
    render: function () {
        var self = this

        var headerTitle = this.state.management ? 
            ((this.state.shop && this.state.shop.name) || 'Shop') + ' - Verwaltung' : 
            (this.state.shop && this.state.shop.name) || 'Shop'
            
        var headerNode = Vue.h('header', { 'class': 'shop-header' }, [
            Vue.h('h1', null, headerTitle),
            Vue.h('button', { 'class': 'btn-close', onClick: this.handleClose }, '×')
        ])

        var bodyChildren = []

        if (this.state.loading) {
            bodyChildren.push(Vue.h('section', { 'class': 'shop-loading' }, 'Laden...'))
        } else {
            if (this.state.error) {
                bodyChildren.push(Vue.h('div', { 'class': 'shop-error' }, this.state.error))
            }

            if (!this.state.error && this.state.shop) {
                if (!this.state.shop.owner && this.state.shop.config) {
                    bodyChildren.push(
                        Vue.h('div', { 'class': 'shop-purchase-banner' }, [
                            Vue.h('div', null, 'Dieser Shop steht zum Verkauf.'),
                            Vue.h('div', null, 'Preis: $' + this.state.shop.config.price),
                            Vue.h('button', { 'class': 'btn', onClick: this.claimShop }, 'Shop kaufen')
                        ])
                    )
                }

                var info = Vue.h('div', { 'class': 'shop-info' }, [
                    Vue.h('div', null, 'Level: ' + this.state.shop.level),
                    Vue.h('div', null, 'XP: ' + this.state.shop.xp),
                    Vue.h('div', null, 'Saldo: $' + this.state.shop.balance),
                    Vue.h('button', { 'class': 'btn', onClick: this.withdrawBalance }, 'Guthaben abheben')
                ])

                var slotsTitle = this.state.management ? 'Shop-Verwaltung' : 'Angebote'
                var slotsWrapper = Vue.h('div', { 'class': 'shop-section' }, [
                    Vue.h('h2', null, slotsTitle),
                    Vue.h('div', { 'class': 'slot-list' }, this.buildSlotCards())
                ])

                bodyChildren.push(info)
                bodyChildren.push(slotsWrapper)
                if (this.state.shop.upgradesAvailable) {
                    bodyChildren.push(this.buildUpgradeCards())
                }
            } else if (!this.state.error) {
                bodyChildren.push(Vue.h('div', { 'class': 'shop-no-data' }, 'Keine Daten verfügbar.'))
            }
        }

        var panelNode = Vue.h('div', { 'class': 'shop-panel' }, [headerNode].concat(bodyChildren))

        return Vue.h(
            'div',
            { 'class': 'shop-wrapper', style: this.state.visible ? null : 'display: none' },
            [panelNode]
        )
    }
}

Vue.createApp(ShopApp).mount('#app')

