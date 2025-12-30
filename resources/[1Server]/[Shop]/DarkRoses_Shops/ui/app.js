let currentShopID = null;
let currentProducts = [];
let currentChart = null;
let inventoryItems = [];
let selectedEmployee = null;
let rankList = [];
let availablePlayers = [];
let sellPrice = null;

$(function() {
  const ctx = $('#line-chart')[0].getContext('2d');

  $(document).on('click', '.normal__shops--filter, .dashboard__shops--filter, .shops__modal--menuFilter', function(e) {
    e.preventDefault();
    $(this).toggleClass('active');
  });

  $(document).on('click', function(e) {
    if (!$(e.target).closest('.normal__shops--filter, .dashboard__shops--filter, .shops__modal--menuFilter').length) {
      $('.normal__shops--filter, .dashboard__shops--filter, .shops__modal--menuFilter').removeClass('active');
    }
  });

  $(document).on('click', '.normal__shops--filterItem, .dashboard__shops--filterItem, .shops__modal--menuFilterItem', function(e) {
    e.stopPropagation();
    const selectedItem = $(this).text();
    $(this).closest('.normal__shops--filter, .dashboard__shops--filter, .shops__modal--menuFilter').find('.normal__shops--filterTitle, .dashboard__shops--filterTitle, .shops__modal--menuFilterTitle').text(selectedItem);
    $('.normal__shops--filter, .dashboard__shops--filter, .shops__modal--menuFilter').removeClass('active');
    
    renderProducts(currentProducts, selectedItem);
  
  });

  $(document).on('input', '.normal__shops--searchInput', function(e) {
    e.preventDefault();
    const searchVal = $(this).val().toLowerCase();
    let hasResult = false;
    
    $('.normal__shops--product').each(function() {
      const productName = $(this).find('.normal__shops--productTitle').text().toLowerCase();
      if (productName.startsWith(searchVal)) {
        $(this).fadeIn('fast');
        hasResult = true;
      } else {
        $(this).fadeOut('fast');
      }
    });

    if (!hasResult) {
      $('.normal__shops--productsList').append('<div class="no-results">No products found.</div>');
    } else {
      $('.no-results').remove();
    }
  });

  $(document).on('input', '.dashboard__shops--employeeActionsSearch input', function() {
    const searchValue = $(this).val().toLowerCase();
    searchEmployees(searchValue);
  });

  function searchEmployees(searchValue) {
    $('.dashboard__shops--employeeList-item').each(function() {
      const employeeName = $(this).find('.dashboard__shops--employeeList-itemNameText').text().toLowerCase();
      if (employeeName.startsWith(searchValue)) {
        $(this).fadeIn('fast');
      } else {
        $(this).fadeOut('fast');
      }
    });

    if ($('.dashboard__shops--employeeList-item:visible').length === 0) {
      if ($('.no-results').length === 0) {
        $('.dashboard__shops--employeeList').append('<div class="no-results">No employees found.</div>');
      }
    } else {
      $('.no-results').remove();
    }
  };

  $(document).on('click', '.dashboard__shops--navBtn', function(e) {
    e.preventDefault();
    $('.dashboard__shops--navBtn').removeClass('active ripple');
    $(this).addClass('active ripple');
    
    var pageId = $(this).attr('id').replace('Btn', '');
    $('.dashboard__shops--page').hide();
    $('#' + pageId).show();
  });

  function moneyFormat(number, x = 3) {
    if (number === 0) return "$0";
    number = Math.round(number);
    var re = '\\d(?=(\\d{' + (x || 3) + '})+$)';
    return "$" + number.toString().replace(new RegExp(re, 'g'), '$&,');
  };

  function initShops(type, data) {
    if (type === 'normal') {
      $('.normal__shops--cartList').empty();
      $('.normal__shops--wrapper').data('shop-id', currentShopID);
      if (Array.isArray(data.itemsToSell)) {
        renderProducts(data.itemsToSell, 'All');
        updateCartTotal();
        updateCategoryFilter(data.categories);
        $('.normal__shops--showTitle').text(data.shopOwnerName || 'Shop');
        $('.normal__shops--searchInput').val('');
        $('.normal__shops--filterTitle, .dashboard__shops--filterTitle').text('All');
      } else {
        $('.normal__shops--productsList').append('<div class="no-results">No products available.</div>');
      }
    } else if (type === 'dashboard') {
      $('.dashboard__shops--wrapper').data('shop-id', currentShopID);
    }
  };

  function updateCategoryFilter(categories) {
    const filterList = $('.normal__shops--filterList');
    filterList.empty();
    filterList.append('<div class="normal__shops--filterItem">All</div>');
    categories.forEach(category => {
      filterList.append(`<div class="normal__shops--filterItem">${category}</div>`);
    });
  };

  function checkImageExists(url) {
    return new Promise((resolve) => {
      const img = new Image();
      img.onload = () => resolve(true);
      img.onerror = () => resolve(false);
      img.src = url;
    });
  };
  
  async function renderProducts(products, category) {
    const productsList = $('.normal__shops--productsList');
    productsList.empty();
  
    if (!Array.isArray(products)) {
      productsList.append('<div class="no-results">No products available.</div>');
      return;
    }
  
    let hasProducts = false;
    
    for (const product of products) {
      if (category === 'All' || (product.category && product.category.toLowerCase() === category.toLowerCase())) {
        const placeholderImg = 'nui://inventory_images/images/none.webp';
        let imageSrc = placeholderImg;

        if (product.customImage) {
          imageSrc = product.customImage;
        } else {
          const imagePath = `nui://inventory_images/images/${product.Item}.webp`;
          const imageExists = await checkImageExists(imagePath);
          imageSrc = imageExists ? imagePath : placeholderImg;
        }
  
        const productHtml = `
          <div class="normal__shops--product" data-id="${product.id}" data-available="${product.amount}">
            <div class="normal__shops--productTop">
              <div class="normal__shops--productTitle">${product.label}</div>
              <div class="normal__shops--productTotal">
                <i class="fa-solid fa-box"></i>
                <span>${product.amount}</span>
              </div>
            </div>
            <img src="${imageSrc}" alt="${product.label}" class="product__img">
            <div class="normal__shops--productDescription">${product.description || ''}</div>
            <div class="normal__shops--productBottom">
              <div class="normal__shops--productPrice">${moneyFormat(product.price)}</div>
              <button class="normal__shops--productBtn ripple">
                <i class="fa-solid fa-cart-shopping"></i>
                Add Cart
              </button>
            </div>
          </div>
        `;
        productsList.append(productHtml);
        hasProducts = true;
      }
    }
  
    if (!hasProducts) {
      productsList.append('<div class="no-results">No products found in this category.</div>');
    }
  };

  function updateCartTotal() {
    let total = 0;
    $('.normal__shops--cartItem').each(function() {
      const priceText = $(this).find('.normal__shops--cartItemPrice').text().replace('$', '').replace(',', '');
      const price = parseFloat(priceText);
      const quantity = parseInt($(this).find('.normal__shops--cartItemOptionNum').text());
      if (!isNaN(price) && !isNaN(quantity)) {
        total += price * quantity;
      } else {
        console.error('Invalid price or quantity:', priceText, quantity);
      }
    });
    $('.normal__shops--totalPrice').text(moneyFormat(total));
  };

  function clearCart() {
    $('.normal__shops--cartList').empty();
    updateCartTotal();
  }

  $(document).on('click', '.normal__shops--productBtn', function(e) {
    e.preventDefault();
    const product = $(this).closest('.normal__shops--product');
    const id = product.data('id');
    const title = product.find('.normal__shops--productTitle').text();
    const priceText = product.find('.normal__shops--productPrice').text();
    const price = parseFloat(priceText.replace('$', '').replace(',', ''));
    const img = product.find('.product__img').attr('src');
  
    addToCart(id, title, price, img);
  });
  
  function addToCart(id, title, price, img) {
    const product = $(`.normal__shops--product[data-id="${id}"]`);
    const availableAmount = parseInt(product.data('available'));
  
    let existingItem = $(`.normal__shops--cartItem[data-id="${id}"]`);
    if (existingItem.length > 0) {
      let currentQuantity = parseInt(existingItem.find('.normal__shops--cartItemOptionNum').text());
      if (currentQuantity < availableAmount) {
        currentQuantity++;
        existingItem.find('.normal__shops--cartItemOptionNum').text(currentQuantity);
      } else {
        console.log('Maximum available quantity reached for this item.');
        return;
      }
    } else {
      if (availableAmount > 0) {
        const cartItemHtml = `
          <div class="normal__shops--cartItem" data-id="${id}">
            <img src="${img}" alt="${title}" class="normal__shops--cartItemImg">
            <div class="normal__shops--cartBody">
              <div class="normal__shops--cartItem-top">
                <div class="normal__shops--cartItemTitle">${title}</div>
                <div class="normal__shops--cartItemPrice">${moneyFormat(price)}</div>
              </div>
              <div class="normal__shops--cartItem-bottom">
                <div class="normal__shops--cartItemOption">
                  <i class="fa-solid fa-plus normal__shops--cartItemOptionPlus"></i>
                  <span class="normal__shops--cartItemOptionNum">1</span>
                  <i class="fa-solid fa-minus normal__shops--cartItemOptionMinus"></i>
                </div>
                <button class="normal__shops--cartItemBtn ripple">
                  <i class="fa-solid fa-trash"></i>
                  <span>remove</span>
                </button>
              </div>
            </div>
          </div>
        `;
        $('.normal__shops--cartList').append(cartItemHtml);
      } else {
        console.log('This item is out of stock.');
        return;
      }
    }
    updateCartTotal();
  };

  $(document).on('click', '.normal__shops--cartItemOptionMinus, .normal__shops--cartItemOptionPlus', function() {
    const cartItem = $(this).closest('.normal__shops--cartItem');
    const id = cartItem.data('id');
    const product = $(`.normal__shops--product[data-id="${id}"]`);
    const availableAmount = parseInt(product.data('available'));
  
    let quantityElement = cartItem.find('.normal__shops--cartItemOptionNum');
    let quantity = parseInt(quantityElement.text());

    if ($(this).hasClass('normal__shops--cartItemOptionMinus')) {
      if (quantity > 1) {
        quantity--;
      } else {
        cartItem.remove();
      }
    } else if ($(this).hasClass('normal__shops--cartItemOptionPlus')) {
      if (quantity < availableAmount) {
        quantity++;
      } else {
        console.log('Maximum available quantity reached for this item.');
        return;
      }
    }

    quantityElement.text(quantity);
    updateCartTotal();
  });
  
  $(document).on('click', '.normal__shops--cartItemBtn', function(e) {
    e.preventDefault();
    $(this).closest('.normal__shops--cartItem').remove();
    updateCartTotal();
  });
  
  $(document).on('click', '.normal__shops--btn', function(e) {
    e.preventDefault();
    const paymentMethod = $(this).hasClass('cash') ? 'money' : 'bank';
    const items = [];
    let totalPrice = 0;
  
    // console.log(currentShopID);

    $('.normal__shops--cartItem').each(function() {
      const id = $(this).data('id');
      const quantity = parseInt($(this).find('.normal__shops--cartItemOptionNum').text());
      const price = parseFloat($(this).find('.normal__shops--cartItemPrice').text().replace('$', '').replace(',', ''));
      items.push({ id, quantity });
      console.log(price);
      totalPrice += price * quantity;
    });
  
    $.post(`https://${GetParentResourceName()}/buy`, JSON.stringify({ 
      shopID: currentShopID,
      paymentMethod: paymentMethod,
      items: items,
      totalPrice: totalPrice
    }));

    clearCart();
  });

  function updateDashboardOverview(data) {
    $('#total-revenue .dashboard__shops--allTotalItemValue').text(moneyFormat(data.totalRevenue));
    $('#total-products .dashboard__shops--allTotalItemValue').text(data.totalProductsSold);
    $('#total-staffs .dashboard__shops--allTotalItemValue').text(data.totalStaffs);
  };

  function updateAverageRevenueChart(revenueLog) {
    if (currentChart) {
      currentChart.destroy();
    }
  
    const sortedLog = revenueLog.sort((a, b) => new Date(b.timeStamp) - new Date(a.timeStamp)).slice(0, 10);
  
    const labels = sortedLog.map((_, index) => `Purchase #${index + 1}`);
    const revenueData = sortedLog.map(entry => entry.revenue).reverse();
    const itemsPurchasedData = sortedLog.map(entry => entry.itemsPurchasedAmount).reverse();
  
    currentChart = new Chart(ctx, {
      type: 'line',
      data: {
        labels: labels,
        datasets: [{
          label: 'Revenue',
          data: revenueData,
          borderColor: '#ffc471',
          yAxisID: 'y-axis-1',
        }, {
          label: 'Items Purchased',
          data: itemsPurchasedData,
          borderColor: '#fff',
          yAxisID: 'y-axis-2',
        }]
      },
      options: {
        responsive: true,
        scales: {
          x: {
            grid: {
              display: false
            },
            ticks: {
              color: '#A0A0A0',
            }
          },
          'y-axis-1': {
            type: 'linear',
            position: 'left',
            ticks: {
              callback: function(value) {
                return moneyFormat(value);
              },
              color: '#A0A0A0',
            },
            grid: {
              color: 'rgba(160, 160, 160, 0.1)',
            }
          },
          'y-axis-2': {
            type: 'linear',
            position: 'right',
            ticks: {
              color: '#A0A0A0',
            },
            grid: {
              display: false,
            }
          }
        },
        plugins: {
          legend: {
            labels: {
              color: '#A0A0A0',
            }
          }
        }
      }
    });
  }

  function updateTopProducts(products) {
    $('.dashboard__shops--topProductsList').empty();
  
    if (!products || products.length === 0) {
      return;
    }

    const sortedProducts = products.sort((a, b) => b.popularity - a.popularity);

    sortedProducts.forEach((product, index) => {
      const productHtml = `
        <div class="dashboard__shops--topProductsItem" id="product-${index + 1}">
          <div class="dashboard__shops--topProductsItemNumber">${(index + 1).toString().padStart(2, '0')}</div>
          <div class="dashboard__shops--topProductsItemName">${product.itemName}</div>
          <div class="dashboard__shops--topProductsItemPopularity">
            <div class="dashboard__shops--progressbar">
              <div class="dashboard__shops--progressInner" style="width: ${product.popularity.toFixed(0)}%"></div>
            </div>
          </div>
          <div class="dashboard__shops--topProductsItemSales">
            <div class="dashboard__shops--topProductsItemSalesValue">${product.popularity.toFixed(0)}%</div>
          </div>
        </div>
      `;
      $('.dashboard__shops--topProductsList').append(productHtml);
    });
  };

  function updateStaffList(staffs) {
    $('.dashboard__shops--chartRightList').empty();
    staffs.slice(0, 3).forEach((staff, index) => {
      const avatarSrc = getRandomAvatar(staff.id);
      const staffHtml = `
        <div class="dashboard__shops--chartRightList-item" id="staff-${index + 1}">
          <div class="dashboard__shops--chartRightList-itemNumber">${(index + 1).toString().padStart(2, '0')}</div>
          <div class="dashboard__shops--chartRightList-itemName">
            <img src="${avatarSrc}" alt="" class="dashboard__shops--chartRightList-itemNameImg">
            <div class="dashboard__shops--chartRightList-itemNameText">${staff.playername}</div>
          </div>
          <div class="dashboard__shops--chartRightList-itemTime">
            <div class="dashboard__shops--chartRightList-itemTimeValue role-${staff.rankOrder}">${staff.rank}</div>
          </div>
        </div>
      `;
      $('.dashboard__shops--chartRightList').append(staffHtml);
    });
  };

  async function updateProductsList(products) {
    $('.dashboard__shops--productList').empty();
    products.forEach(async product => {
      const placeholderImg = 'nui://inventory_images/images/none.webp';
      let imageSrc = placeholderImg;

      if (product.customImage) {
        imageSrc = product.customImage;
      } else {
        const imagePath = `nui://inventory_images/images/${product.Item}.webp`;
        const productImg = await checkImageExists(imagePath);
        imageSrc = productImg ? imagePath : placeholderImg;
      }

      const productHtml = `
        <div class="dashboard__shops--productItem" data-item-id="${product.id}" data-item="${product.Item}" data-item-category="${product.category}">
          <div class="dashboard__shops--productItemHeader">
            <div class="dashboard__shops--productItemHeaderTitle">${product.label}</div>
            <div class="dashboard__shops--productInStock">
              <i class="fa-solid fa-box"></i>
              <span>${product.amount}</span>
            </div>
          </div>
          <img src="${imageSrc}" class="dashboard__shops--productItemImg" />
          <div class="dashboard__shops--productItemDescription">${product.description}</div>
          <div class="dashboard__shops--productBottom">
            <div class="dashboard__shops--productPrice">${moneyFormat(product.price)}</div>
            <button class="dashboard__shops--productBtn ripple">
              <i class="fa-solid fa-pen-to-square"></i>
              Edit
            </button>
          </div>
        </div>
      `;
      $('.dashboard__shops--productList').append(productHtml);
    });
  };

  function showModal(modalId) {
    $(`#${modalId}`).find('.shops__modal--wrapper').removeClass('animate__zoomOut').addClass('animate__zoomIn');
    $(`#${modalId}`).fadeIn('150');
  };
  
  function hideModal(modalId) {
    const $modal = $(`#${modalId}`);
    if ($modal.length === 0) {
      console.error('Modal not found:', modalId);
      return;
    }
    $modal.find('.shops__modal--wrapper').removeClass('animate__zoomIn').addClass('animate__zoomOut');
    setTimeout(() => {
      $modal.fadeOut('150', function() {
        $modal.find('input, textarea').val('');
        $modal.find('.shops__modal--dropdownSelected').text('Select an item');
        $modal.find('.shops__modal--menuFilterTitle').text('All');
        $modal.find('label').removeClass('error')
      });
    }, 350);
  };

  function populateItemDropdown() {
    const dropdownList = $('#addItemName');
    dropdownList.empty();
    inventoryItems.forEach(item => {
      dropdownList.append(`<div class="shops__modal--dropdownItem" data-item="${item.name}">${item.label}</div>`);
    });
  }; 

  $(document).on('click', '#addItemBtn', function() {
    showModal('addItemModal');
    populateItemDropdown();
  });

  $(document).on('click', '.shops__modal--dropdown', function(e) {
    e.stopPropagation();
    $(this).toggleClass('active');
    
    if ($(this).hasClass('active')) {
      $(this).find('.shops__modal--dropdownItem').each(function(index) {
        $(this).css({
          'transition-delay': `${index * 0.05}s`
        });
      });
    } else {
      $(this).find('.shops__modal--dropdownItem').css({
        'transition-delay': '0s'
      });
    }
  });
  
  $(document).on('click', '.shops__modal--dropdownItem', function(e) {
    e.stopPropagation();
    const selectedText = $(this).text();
    const selectedItem = $(this).data('item');
    const $dropdown = $(this).closest('.shops__modal--dropdown');
    
    $dropdown.find('.shops__modal--dropdownSelected').text(selectedText);
    $dropdown.removeClass('active');
    
    $('#addItemModal').data('selectedItem', selectedItem);
  });
  
  $(document).on('click', function(event) {
    if (!$(event.target).closest('.shops__modal--dropdown').length) {
      $('.shops__modal--dropdown').removeClass('active');
    }
  });

  function isValidNumber(value) {
    return value !== '' && !isNaN(parseFloat(value)) && isFinite(value) && parseFloat(value) >= 0;
  };

  function refreshDbProductList() {
    $.post(`https://${GetParentResourceName()}/getUpdatedItemsList`, JSON.stringify({ shopID: currentShopID }));
  };

  $(document).on('click', '.shops__modal--btn.add__item', function() {
    const modalId = getModalId(this);
    const selectedItem = $(`#${modalId}`).data('selectedItem');
    const itemLabel = $(`#${modalId} .shops__modal--dropdownSelected`).text();
    const itemDescription = $(`#${modalId} #addItemDescription`).val();
    const itemPrice = $(`#${modalId} #addItemPrice`).val();
    const itemAmount = $(`#${modalId} #addItemAmount`).val();
    const itemCategory = $(`#${modalId} .shops__modal--menuFilterTitle`).text();
  
    let hasError = false;

    if (!selectedItem || itemLabel === 'Select an item') {
      $(`#${modalId} .shops__modal--dropdownLabel`).addClass('error');
      hasError = true;
    } else {
      $(`#${modalId} .shops__modal--dropdownLabel`).removeClass('error');
    }
  
    if (!itemDescription) {
      $(`#${modalId} label[for="addItemDescription"]`).addClass('error');
      $(`#${modalId} label[for="addItemDescription"]`).text('Description cannot be empty');
      hasError = true;
    } else {
      $(`#${modalId} label[for="addItemDescription"]`).removeClass('error');
      $(`#${modalId} label[for="addItemDescription"]`).text('Item Description');
    }
  
    if (!isValidNumber(itemPrice)) {
      $(`#${modalId} label[for="addItemPrice"]`).addClass('error');
      $(`#${modalId} label[for="addItemPrice"]`).text('It must be a valid number');
      hasError = true;
    } else {
      $(`#${modalId} label[for="addItemPrice"]`).removeClass('error');
      $(`#${modalId} label[for="addItemPrice"]`).text('Item Price');
    }
  
    if (!isValidNumber(itemAmount)) {
      $(`#${modalId} label[for="addItemAmount"]`).addClass('error');
      $(`#${modalId} label[for="addItemAmount"]`).text('It must be a valid number');
      hasError = true;
    } else {
      $(`#${modalId} label[for="addItemAmount"]`).removeClass('error');
      $(`#${modalId} label[for="addItemAmount"]`).text('Item In Stock');
    }
  
    if (hasError) return;
  
    const data = {
      shopID: currentShopID,
      itemName: selectedItem,
      itemLabel: itemLabel,
      itemDescription: itemDescription,
      itemCategory: itemCategory,
      itemsInStock: parseInt(itemAmount),
      itemPrice: parseFloat(itemPrice)
    };

  
    $.post(`https://${GetParentResourceName()}/addItemFromShop`, JSON.stringify(data));
  
    hideModal(modalId);
    refreshDbProductList();
  });

  function getModalId(element) {
    return $(element).closest('.shops__modal--container').attr('id');
  };
  
  $(document).on('click', '.shops__modal--headerClose', function() {
    const modalId = getModalId(this);
    hideModal(modalId);
  });

  $(document).on('click', '.dashboard__shops--productBtn', function() {
    const product = $(this).closest('.dashboard__shops--productItem');
    const productName = product.data('item');
    const productLabel = product.find('.dashboard__shops--productItemHeaderTitle').text();
    const productDescription = product.find('.dashboard__shops--productItemDescription').text();
    const productPrice = product.find('.dashboard__shops--productPrice').text().replace(/[^0-9.]/g, '');
    const productAmount = product.find('.dashboard__shops--productInStock span').text();
    const productCategory = product.data('item-category');
  
    const modalId = 'editItemModal';
    $(`#${modalId}`).data('item', productName);
    $(`#${modalId} #itemName`).val(productLabel);
    $(`#${modalId} #itemDescription`).val(productDescription);
    $(`#${modalId} #itemPrice`).val(productPrice);
    $(`#${modalId} #itemAmount`).val(productAmount);
    $(`#${modalId} .shops__modal--menuFilterTitle`).text(productCategory || 'All');
  
    showModal(modalId);
  });

  $(document).on('click', '.shops__modal--btn.save__changes', function() {
    const modalId = getModalId(this);
    const itemName = $(`#${modalId}`).data('item');
    const itemLabel = $(`#${modalId} #itemName`).val();
    const itemDescription = $(`#${modalId} #itemDescription`).val();
    const itemPrice = $(`#${modalId} #itemPrice`).val();
    const itemAmount = parseInt($(`#${modalId} #itemAmount`).val(), 10);
    
    let hasError = false;
  
    if (!itemLabel) {
      $(`#${modalId} label[for="itemName"]`).addClass('error');
      $(`#${modalId} label[for="itemName"]`).text('Item name cannot be empty');
      hasError = true;
    } else {
      $(`#${modalId} label[for="itemName"]`).removeClass('error');
      $(`#${modalId} label[for="itemName"]`).text('Change Item Name');
    }
  
    if (!itemDescription) {
      $(`#${modalId} label[for="itemDescription"]`).addClass('error');
      $(`#${modalId} label[for="itemDescription"]`).text('Description cannot be empty');
      hasError = true;
    } else {
      $(`#${modalId} label[for="itemDescription"]`).removeClass('error');
      $(`#${modalId} label[for="itemDescription"]`).text('Change Item Description');
    }
  
    if (!isValidNumber(itemPrice)) {
      $(`#${modalId} label[for="itemPrice"]`).addClass('error');
      $(`#${modalId} label[for="itemPrice"]`).text('It must be a valid number');
      hasError = true;
    } else {
      $(`#${modalId} label[for="itemPrice"]`).removeClass('error');
      $(`#${modalId} label[for="itemPrice"]`).text('Change Item Price');
    }
  
    if (!isValidNumber(itemAmount)) {
      $(`#${modalId} label[for="itemAmount"]`).addClass('error');
      $(`#${modalId} label[for="itemAmount"]`).text('It must be a valid number');
      hasError = true;
    } else {
      $(`#${modalId} label[for="itemAmount"]`).removeClass('error');
      $(`#${modalId} label[for="itemAmount"]`).text('Change Item In Stock');
    }
  
    if (hasError) return;
  
    const data = {
      shopID: currentShopID,
      itemName: itemName,
      itemLabel: itemLabel,
      itemDescription: itemDescription,
      itemPrice: itemPrice,
      itemsInStock: itemAmount
    };
  
    $.post(`https://${GetParentResourceName()}/updateItem`, JSON.stringify(data));
  
    hideModal(modalId);
    refreshDbProductList();
  });

  $(document).on('click', '.shops__modal--btn.delete__item', function() {
    const modalId = getModalId(this);
    const itemName = $(`#${modalId} #itemName`).val();
    const amountLeft = parseInt($(`#${modalId} #itemAmount`).val());
  
    const data = {
      shopID: currentShopID,
      itemName: itemName,
      amountLeft: amountLeft
    };
  
    $.post(`https://${GetParentResourceName()}/removeItemFromShop`, JSON.stringify(data));
  
    hideModal(modalId);
    refreshDbProductList();
  });

  $(document).on('click', '#sellShopBtn', function(e) {
    e.preventDefault();
    $('#sellShopModal .shops__modal--bodyTitle').text(`Are you want to sell the shop for ${moneyFormat(sellPrice)}?`);
    showModal('sellShopModal');
  });

  $(document).on('click', '#sellShopModal .shops__modal--btn.sell', function(e) {
    e.preventDefault();
    $.post(`https://${GetParentResourceName()}/sellShop`, JSON.stringify({ shopID: currentShopID, sellPrice: sellPrice }));
    hideModal('sellShopModal');
    closeDashboard();
  });

  function closeDashboard() {
    $('.dashboard__shops--wrapper').removeClass('animate__fadeInUp').addClass('animate__fadeOutDown');
    setTimeout(() => {
      $('body').fadeOut('150');
      $('.dashboard__shops--wrapper').hide();
      $.post(`https://${GetParentResourceName()}/closeUI`, JSON.stringify({}));
    }, 500);
  };

  $(document).on('click', '#recruitEmployeeBtn', function() {
    updateRecruitModal();
    showModal('recruitEmployeeModal');
  });
  
  function updateRecruitModal() {
    const $dropdownList = $('#recruitEmployeeModal #recruitEmployeeList');
    $dropdownList.empty();
    availablePlayers.forEach(player => {
      $dropdownList.append(`<div class="shops__modal--dropdownItem" data-player-source="${player.source}">${player.name}</div>`);
    });
  }
  
  $(document).on('click', '#recruitEmployeeModal .shops__modal--dropdownItem', function() {
    const selectedPlayerName = $(this).text();
    const selectedPlayerSource = $(this).data('player-source');
    $('#recruitEmployeeModal .shops__modal--dropdownSelected').text(selectedPlayerName);
    $('#recruitEmployeeModal .shops__modal--dropdownSelected').data('selected-player-source', selectedPlayerSource);
  });
  
  $(document).on('click', '#recruitEmployeeModal .shops__modal--btn.recruit', function() {
    const selectedPlayerSource = $('#recruitEmployeeModal .shops__modal--dropdownSelected').data('selected-player-source');
    
    if (selectedPlayerSource) {
      $.post(`https://${GetParentResourceName()}/hireEmployee`, JSON.stringify({
        shopID: currentShopID,
        targetSource: selectedPlayerSource
      }));
      
      hideModal('recruitEmployeeModal');
    } else {
      console.error('No player selected for recruitment');
    }
  });

  function updateEmployeesList(employees) {
    $('.dashboard__shops--employeeList').empty();
    $('.no-results').remove();
    employees.forEach(employee => {
      const avatarSrc = getRandomAvatar(employee.id);
      const employeeHtml = `
        <div class="dashboard__shops--employeeList-item" data-employee-identifier="${employee.identifier}">
          <div class="dashboard__shops--employeeList-itemName">
            <img src="${avatarSrc}" alt="" class="dashboard__shops--employeeList-itemNameImg">
            <div class="dashboard__shops--employeeList-itemNameText">${employee.playername}</div>
          </div>
          <div class="dashboard__shops--employeeList-itemRole role-${employee.rankOrder}">
            <div class="dashboard__shops--employeeList-itemRoleValue">${employee.rank}</div>
          </div>
          <div class="dashboard__shops--employeeList-itemStatus ${employee.status.toLowerCase()}">${employee.status}</div>
          <div class="dashboard__shops--employeeList-itemAction">
            <div class="employeeList__btn transfer ripple">
              <i class="fa-solid fa-right-left"></i>
              <span>Transfer</span>
            </div>
            <div class="employeeList__btn edit ripple">
              <i class="fa-solid fa-pen-to-square"></i>
              <span>Edit</span>
            </div>
            <div class="employeeList__btn fire ripple">
              <i class="fa-solid fa-trash"></i>
              <span>Fire</span>
            </div>
          </div>
        </div>
      `;
      $('.dashboard__shops--employeeList').append(employeeHtml);
    });
    $('.dashboard__shops--employeeActionsSearch input').val('');
  };

  $(document).on('click', '.employeeList__btn.transfer', function() {
    const $employeeItem = $(this).closest('.dashboard__shops--employeeList-item');
    selectedEmployee = {
      name: $employeeItem.find('.dashboard__shops--employeeList-itemNameText').text(),
      identifier: $employeeItem.data('employee-identifier')
    };
    
    updateTransferModal();
    showModal('transferEmployeeModal');
  });

  function updateTransferModal() {
    if (selectedEmployee) {
      $('#transferEmployeeModal .shops__modal--bodyTitle').text(`Are you want to transfer ${selectedEmployee.name} the ownership?`);
    } else {
      console.error('No employee selected for transfer');
    }
  };

  $(document).on('click', '#transferEmployeeModal .shops__modal--btn.transfer', function() {
    if (selectedEmployee) {
      $.post(`https://${GetParentResourceName()}/transferEmployee`, JSON.stringify({
        shopID: currentShopID,
        targetIdentifier: selectedEmployee.identifier
      }));
      
      hideModal('transferEmployeeModal');
      selectedEmployee = null;
    } else {
      console.error('No employee selected for transfer');
    }
  });

  $(document).on('click', '.employeeList__btn.edit', function() {
    const $employeeItem = $(this).closest('.dashboard__shops--employeeList-item');
    selectedEmployee = {
      name: $employeeItem.find('.dashboard__shops--employeeList-itemNameText').text(),
      identifier: $employeeItem.data('employee-identifier'),
      currentRole: $employeeItem.find('.dashboard__shops--employeeList-itemRoleValue').text()
    };
    
    updateEditModal();
    showModal('editEmployeeModal');
  });

  function updateEditModal() {
    if (selectedEmployee) {
      $('#editEmployeeModal .shops__modal--dropdownSelected').text(selectedEmployee.currentRole);
      
      const $dropdownList = $('#editEmployeeModal #employeeRole');
      $dropdownList.empty();
      rankList.forEach(rank => {
        $dropdownList.append(`<div class="shops__modal--dropdownItem" data-rank-id="${rank.id}" data-rank-name="${rank.name}">${rank.label}</div>`);
      });
    } else {
      console.error('No employee selected for editing');
    }
  };

  $(document).on('click', '#editEmployeeModal .shops__modal--dropdownItem', function() {
    const selectedRole = $(this).text();
    const selectedRankId = $(this).data('rank-id');
    const selectedRankName = $(this).data('rank-name');
    $('#editEmployeeModal .shops__modal--dropdownSelected').text(selectedRole);
    $('#editEmployeeModal .shops__modal--dropdownSelected').data('selected-rank-id', selectedRankId);
    $('#editEmployeeModal .shops__modal--dropdownSelected').data('selected-rank-name', selectedRankName);
  });

  $(document).on('click', '#editEmployeeModal .shops__modal--btn.save__edit', function() {
    if (selectedEmployee) {
      const newRankId = $('#editEmployeeModal .shops__modal--dropdownSelected').data('selected-rank-id');
      const newRankName = $('#editEmployeeModal .shops__modal--dropdownSelected').data('selected-rank-name');
  
      if (newRankId !== undefined && newRankName !== undefined) {
        console.log('Editing employee:', selectedEmployee);
        console.log('New rank ID:', newRankId);
        console.log('New rank name:', newRankName);
  
        $.post(`https://${GetParentResourceName()}/editEmployee`, JSON.stringify({
          shopID: currentShopID,
          targetIdentifier: selectedEmployee.identifier,
          newRank: newRankId
        }));
        
        hideModal('editEmployeeModal');
        selectedEmployee = null;
      } else {
        console.error('Invalid rank selected. Rank ID:', newRankId, 'Rank Name:', newRankName);
      }
    } else {
      console.error('No employee selected for editing');
    }
  });

  $(document).on('click', '.employeeList__btn.fire', function() {
    const $employeeItem = $(this).closest('.dashboard__shops--employeeList-item');
    selectedEmployee = {
      name: $employeeItem.find('.dashboard__shops--employeeList-itemNameText').text(),
      identifier: $employeeItem.data('employee-identifier')
    };
    
    updateFireModal();
    showModal('fireEmployeeModal');
  });

  function updateFireModal() {
    if (selectedEmployee) {
      $('#fireEmployeeModal .shops__modal--bodyTitle').text(`Are you want to fire ${selectedEmployee.name}?`);
    } else {
      console.error('No employee selected for firing');
    }
  };

  $(document).on('click', '#fireEmployeeModal .shops__modal--btn.fire', function() {
    if (selectedEmployee) {
      $.post(`https://${GetParentResourceName()}/fireEmployee`, JSON.stringify({
        shopID: currentShopID,
        targetIdentifier: selectedEmployee.identifier
      }));
      
      hideModal('fireEmployeeModal');
      selectedEmployee = null;
    } else {
      console.error('No employee selected for firing');
    }
  });

  function updateTransactionHistory(log) {
    const transactionList = $('.dashboard__shops--walletBodyTransactionsList');
    transactionList.empty();
  
    log.forEach(transaction => {
      const transactionItem = `
        <div class="dashboard__shops--walletBodyTransactionsListItem">
          <div class="dashboard__shops--walletBodyTransactionsListItemDate">${transaction.timeStamp}</div>
          <div class="dashboard__shops--walletBodyTransactionsListItemName">${transaction.itemsPurchasedAmount} products</div>
          <div class="dashboard__shops--walletBodyTransactionsListItemPrice">${moneyFormat(transaction.revenue)}</div>
        </div>
      `;
      transactionList.append(transactionItem);
    });
  };

  $(document).on('click', '#depositBtn', function() {
    showModal('depositModal');
  });
  
  $(document).on('click', '#withdrawBtn', function() {
    showModal('withdrawModal');
  });
  
  $(document).on('click', '.shops__modal--btn.deposit', function() {
    const amount = parseFloat($('#depositAmount').val());
    if (isNaN(amount) || amount <= 0) {
      $('label[for="depositAmount"]').text('Please enter a valid amount');
      return;
    }
    $.post(`https://${GetParentResourceName()}/depositToWallet`, JSON.stringify({ shopID: currentShopID, amount: amount }));
    hideModal('depositModal');
    $('label[for="depositAmount"]').text('Amount');
    $('#depositAmount').val('');
  });
  
  $(document).on('click', '.shops__modal--btn.withdraw', function() {
    const amount = parseFloat($('#withdrawAmount').val());
    if (isNaN(amount) || amount <= 0) {
      $('label[for="withdrawAmount"]').text('Please enter a valid amount');
      return;
    }
    $.post(`https://${GetParentResourceName()}/withdrawFromWallet`, JSON.stringify({ shopID: currentShopID, amount: amount }));
    hideModal('withdrawModal');
    $('label[for="withdrawAmount"]').text('Amount');
    $('#withdrawAmount').val('');
  });

  $(document).on('input', '#depositAmount, #withdrawAmount', function() {
    const inputId = $(this).attr('id');
    $(`label[for="${inputId}"]`).text('Amount');
  });

  function getRandomAvatar(staticId) {
    return staticId % 2 === 0 ? './imgs/male.jpg' : './imgs/female.jpg';
  };

  function handleDashboardData(data) {
    updateDashboardOverview(data.overview);
    updateTopProducts(data.topProducts);
    updateStaffList(data.staffs);
    updateProductsList(data.itemsList);
  
    rankList = data.rankList;
    availablePlayers = data.availablePlayers;
    sellPrice = data.sellPrice;
    updateEmployeesList(data.employees);
    $('#shopOwnerName').text(data.shopOwnerName);
    
    updateAverageRevenueChart(data.revenueLog);
  
    updateWalletData(data);

    $('.dashboard__shops--navBtn').hide();

    if (data.isShopOwner) {
      $('#dashboardBtn, #productsBtn, #employeesBtn, #walletBtn').show();
    }
    
    $('.dashboard__shops--navBtn').removeClass('active ripple');
    $('#dashboardBtn').addClass('active ripple');
    $('.dashboard__shops--page').hide();
    $('#dashboard').show();
  }

  function updateWalletData(data) {
    $('.dashboard__shops--walletBodyHeaderItem:nth-child(1) .dashboard__shops--walletBodyHeaderItemValue').text(moneyFormat(data.overview.totalRevenue));
    $('.dashboard__shops--walletBodyHeaderItem:nth-child(2) .dashboard__shops--walletBodyHeaderItemValue').text(moneyFormat(data.overview.currentRevenue));
    updateTransactionHistory(data.revenueLog);
  }

  function getCategories(items) {
    if (!Array.isArray(items)) {
      console.warn('getCategories: items is not an array', items);
      return [];
    }
    return [...new Set(items.filter(item => item && item.category).map(item => item.category))];
  };

  function getTotalProductsSold(revenueLog) {
    return revenueLog.reduce((total, entry) => {
      return total + entry.itemsPurchasedAmount;
    }, 0);
  };

  $('.close__btn').on('click', function(e) {
    e.preventDefault();
    $('.normal__shops--wrapper').removeClass('animate__fadeInUp').addClass('animate__fadeOutDown');
    setTimeout(() => {
      $('body').fadeOut('150');
      $('.normal__shops--wrapper').hide();
      $.post(`http://${GetParentResourceName()}/closeUI`, JSON.stringify({}));
    }, 500);
  });

  $('.dashboard__shops--logout').on('click', function(e) {
    e.preventDefault();
    $('.dashboard__shops--wrapper').removeClass('animate__fadeInUp').addClass('animate__fadeOutDown');
    setTimeout(() => {
      $('body').fadeOut('150');
      $('.dashboard__shops--wrapper').hide();
      $.post(`http://${GetParentResourceName()}/closeUI`, JSON.stringify({}));
    }, 500);
  });

  $(document).on('keydown', function(e) {
    if (e.which === 27) {
      $('.normal__shops--wrapper').removeClass('animate__fadeInUp').addClass('animate__fadeOutDown');
      $('.dashboard__shops--wrapper').removeClass('animate__fadeInUp').addClass('animate__fadeOutDown');
      setTimeout(() => {
        $('body').fadeOut('150');
        $('.normal__shops--wrapper').hide();
        $('.dashboard__shops--wrapper').hide();
        $.post(`http://${GetParentResourceName()}/closeUI`, JSON.stringify({}));
      }, 500);
    }
  });

  window.addEventListener('message', function(e) {
    let { action, totalRevenue, currentRevenue, revenueLog, itemsToSell, itemsList, employees, inventoryItems: receivedInventoryItems, isShopOwner, shopID, shopOwnerName, rankList: receivedRankList, availablePlayers: receivedAvailablePlayers, sellPrice: receivedSellPrice, topProducts } = e?.data || {};
    switch(action) {
      case 'show':
        $('body').fadeIn('150');
        $('.normal__shops--wrapper').removeClass('animate__fadeOutDown').addClass('animate__fadeInUp').show();
        currentShopID = shopID;
        currentProducts = itemsToSell;
        initShops('normal', { itemsToSell, shopID, categories: getCategories(itemsToSell), shopOwnerName });
        break;
      case 'management':
        $('body').fadeIn('150');
        currentShopID = shopID;
        $('.dashboard__shops--wrapper').removeClass('animate__fadeOutDown').addClass('animate__fadeInUp').show();

        const sortedEmployees = employees.sort((a, b) => a.rankOrder - b.rankOrder);
        
        inventoryItems = receivedInventoryItems;
        
        handleDashboardData({
          overview: {
            totalRevenue: totalRevenue,
            currentRevenue: currentRevenue,
            totalProductsSold: getTotalProductsSold(revenueLog),
            totalStaffs: employees.length
          },
          revenueLog: revenueLog,
          staffs: sortedEmployees.slice(0, 3),
          itemsList: itemsList,
          employees: employees,
          rankList: receivedRankList,
          shopOwnerName: shopOwnerName,
          availablePlayers: receivedAvailablePlayers,
          sellPrice: receivedSellPrice,
          topProducts: topProducts,
          isShopOwner: isShopOwner
        });

        if (!isShopOwner) {
          $('#dashboardBtn, #productsBtn').show();
          $('#employeesBtn, #walletBtn').hide();
        }
        
        break;
      case 'refreshData':
        if (itemsList !== undefined) {
          if (Array.isArray(itemsList)) {
            currentProducts = itemsList;
            updateProductsList(currentProducts);
          } else {
            // console.error('Invalid itemsList format:', itemsList);
          }
        } else {
          // console.warn('itemsList is undefined in refreshData');
        }
  
        if (employees !== undefined) {
          if (Array.isArray(employees)) {
            updateEmployeesList(employees);
          } else {
            // console.error('Invalid employees format:', employees);
          }
        } else {
          // console.warn('employees is undefined in refreshData');
        }

        if (totalRevenue !== undefined && currentRevenue !== undefined && revenueLog !== undefined) {
          updateWalletData({
            overview: {
              totalRevenue: totalRevenue,
              currentRevenue: currentRevenue,
            },
            // totalRevenue: totalRevenue,
            // currentRevenue: currentRevenue,
            revenueLog: revenueLog
          });
        }
        break;
      default:
        break;
    }
  });
});