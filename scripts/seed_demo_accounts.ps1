$ErrorActionPreference = 'Stop'

$gateway = if ($env:GATEWAY_URL) { $env:GATEWAY_URL.TrimEnd('/') } else { 'http://localhost:8080' }
$password = 'Demo@123456'
$ownerEmail = 'owner.demo@pbl.local'
$staffEmail = 'staff.demo@pbl.local'

function Invoke-JsonApi {
  param(
    [Parameter(Mandatory)] [string] $Method,
    [Parameter(Mandatory)] [string] $Path,
    [string] $Token,
    [object] $Body,
    [hashtable] $ExtraHeaders
  )

  $headers = @{}
  if ($Token) { $headers.Authorization = "Bearer $Token" }
  if ($ExtraHeaders) {
    foreach ($key in $ExtraHeaders.Keys) { $headers[$key] = $ExtraHeaders[$key] }
  }
  $arguments = @{
    Method = $Method
    Uri = "$gateway$Path"
    Headers = $headers
    ContentType = 'application/json; charset=utf-8'
  }
  if ($null -ne $Body) {
    $arguments.Body = $Body | ConvertTo-Json -Depth 12 -Compress
  }
  Invoke-RestMethod @arguments
}

function Wait-Until {
  param([scriptblock] $Condition, [string] $Description)
  foreach ($attempt in 1..30) {
    try { if (& $Condition) { return } } catch { }
    Start-Sleep -Seconds 1
  }
  throw "Timed out waiting for $Description"
}

foreach ($account in @(
  @{ email = $ownerEmail; name = 'Demo Owner' },
  @{ email = $staffEmail; name = 'Demo Sales Staff' }
)) {
  Invoke-JsonApi POST '/platform/api/v1/auth/email/register' -Body @{
    email = $account.email
    password = $password
    name = $account.name
  } | Out-Null
}

$ownerLogin = Invoke-JsonApi POST '/platform/api/v1/auth/email/login' -Body @{
  email = $ownerEmail
  password = $password
}
$ownerToken = $ownerLogin.accessToken

$tenantResult = Invoke-JsonApi POST '/platform/api/v1/tenants' -Token $ownerToken -Body @{
  name = 'PBL Demo Store'
  subdomain = 'pbl-demo-store'
}
$storeToken = $tenantResult.auth.accessToken
$tenantId = $tenantResult.tenant.id
$branches = Invoke-JsonApi GET '/platform/api/v1/branches?limit=100&page=1&status=active' -Token $storeToken
$mainBranch = $branches.data[0]
$secondBranch = Invoke-JsonApi POST '/platform/api/v1/branches' -Token $storeToken -Body @{
  name = 'Chi nhánh Hải Châu'
  code = 'HC01'
}

Wait-Until {
  $warehouses = Invoke-JsonApi GET '/inventory/api/v1/warehouses' -Token $storeToken
  $null -ne $warehouses
} 'inventory service to receive branch projections'

$mainWarehouse = Invoke-JsonApi POST '/inventory/api/v1/warehouses' -Token $storeToken -Body @{
  code = 'WH-MAIN'
  name = 'Kho chính'
  branchId = $mainBranch.id
  isDefault = $true
}
$secondWarehouse = Invoke-JsonApi POST '/inventory/api/v1/warehouses' -Token $storeToken -Body @{
  code = 'WH-HC'
  name = 'Kho Hải Châu'
  branchId = $secondBranch.id
  isDefault = $true
}

Invoke-JsonApi POST '/platform/api/v1/tenants/current/members' -Token $storeToken -Body @{
  email = $staffEmail
  role = 'cashier'
} | Out-Null

$staffLogin = Invoke-JsonApi POST '/platform/api/v1/auth/email/login' -Body @{
  email = $staffEmail
  password = $password
  tenantId = $tenantId
}
$staffToken = $staffLogin.accessToken

$category = Invoke-JsonApi POST '/catalog/api/v1/categories' -Token $storeToken -Body @{ name = 'Thời trang' }
$brand = Invoke-JsonApi POST '/catalog/api/v1/brands' -Token $storeToken -Body @{ name = 'PBL Basics' }
$attribute = Invoke-JsonApi POST '/catalog/api/v1/attributes' -Token $storeToken -Body @{ name = 'Kích thước' }
$sizeM = Invoke-JsonApi POST "/catalog/api/v1/attributes/$($attribute.id)/values" -Token $storeToken -Body @{ value = 'M' }
$sizeL = Invoke-JsonApi POST "/catalog/api/v1/attributes/$($attribute.id)/values" -Token $storeToken -Body @{ value = 'L' }
$product = Invoke-JsonApi POST '/catalog/api/v1/products' -Token $storeToken -Body @{
  name = 'Áo thun PBL Essential'
  categoryId = $category.id
  brandId = $brand.id
  baseUnit = 'cái'
}
$variantM = Invoke-JsonApi POST "/catalog/api/v1/products/$($product.id)/variants" -Token $storeToken -Body @{
  skuCode = 'PBL-TEE-M'
  barcode = '8938505974194'
  basePrice = 159000
  attributes = @(@{ attributeId = $attribute.id; attributeValueId = $sizeM.id })
}
$variantL = Invoke-JsonApi POST "/catalog/api/v1/products/$($product.id)/variants" -Token $storeToken -Body @{
  skuCode = 'PBL-TEE-L'
  basePrice = 169000
  attributes = @(@{ attributeId = $attribute.id; attributeValueId = $sizeL.id })
}

Wait-Until {
  $lookup = Invoke-JsonApi GET "/inventory/api/v1/stock/lookup?code=PBL-TEE-M&branchId=$($mainBranch.id)" -Token $storeToken
  $lookup.variant.id -eq $variantM.id
} 'inventory service to receive catalog projections'

Invoke-JsonApi POST '/inventory/api/v1/stock-receipts' -Token $storeToken -Body @{
  warehouseId = $mainWarehouse.id
  autoPost = $true
  items = @(
    @{ skuId = $variantM.id; qty = '30'; unitCost = 85000 },
    @{ skuId = $variantL.id; qty = '8'; unitCost = 90000 }
  )
} | Out-Null
Invoke-JsonApi POST '/inventory/api/v1/stock-receipts' -Token $storeToken -Body @{
  warehouseId = $secondWarehouse.id
  autoPost = $true
  items = @(
    @{ skuId = $variantM.id; qty = '12'; unitCost = 85000 },
    @{ skuId = $variantL.id; qty = '3'; unitCost = 90000 }
  )
} | Out-Null
Invoke-JsonApi POST '/inventory/api/v1/stock-thresholds' -Token $storeToken -Body @{
  branchId = $secondBranch.id
  variantId = $variantL.id
  minQuantity = 5
} | Out-Null

$tag = Invoke-JsonApi POST '/customer/api/v1/customer-tags' -Token $storeToken -Body @{ name = 'khách-demo' }
$customerA = Invoke-JsonApi POST '/customer/api/v1/customers' -Token $storeToken -Body @{
  name = 'Nguyễn Văn Demo'
  phone = '0901000001'
  email = 'customer.one@pbl.local'
  tagIds = @($tag.id)
  loyalty = @{ enabled = $true; initialPoints = 100 }
}
Invoke-JsonApi POST '/customer/api/v1/customers' -Token $staffToken -Body @{
  name = 'Trần Thị Mẫu'
  phone = '0901000002'
  email = 'customer.two@pbl.local'
} | Out-Null

Wait-Until {
  $registers = Invoke-JsonApi GET "/sales/api/v1/registers?branchId=$($mainBranch.id)" -Token $staffToken
  $registers.data.Count -gt 0
} 'sales service to initialize the default register'
$registers = Invoke-JsonApi GET "/sales/api/v1/registers?branchId=$($mainBranch.id)" -Token $staffToken
$shift = Invoke-JsonApi POST '/sales/api/v1/shifts' -Token $staffToken -Body @{
  registerId = $registers.data[0].id
  openingCash = 1000000
}

Wait-Until {
  $products = Invoke-JsonApi GET '/sales/api/v1/pos/products/lookup?q=PBL-TEE-M' -Token $staffToken
  $null -ne $products
} 'sales service to receive catalog and inventory projections'

$checkoutKey = [guid]::NewGuid().ToString()
Invoke-JsonApi POST '/sales/api/v1/pos/checkout' -Token $staffToken -Body @{
  idempotencyKey = $checkoutKey
  branchId = $mainBranch.id
  warehouseId = $mainWarehouse.id
  shiftId = $shift.id
  customerId = $customerA.id
  lines = @(@{ variantId = $variantM.id; qty = 2 })
  tenders = @(@{ method = 'CASH'; amount = 318000; tenderedCash = 350000 })
} | Out-Null

Invoke-JsonApi POST '/sales/api/v1/orders/omnichannel' -Token $storeToken -Body @{
  branchId = $secondBranch.id
  warehouseId = $secondWarehouse.id
  channelType = 'WEBSITE'
  sourceConnectionId = 'pbl-demo-web'
  externalOrderId = 'DEMO-WEB-001'
  customerId = $customerA.id
  lines = @(@{ variantId = $variantL.id; qty = 1 })
  shippingFee = 30000
  autoConfirm = $true
} | Out-Null

[pscustomobject]@{
  gateway = $gateway
  tenant = 'PBL Demo Store'
  tenantId = $tenantId
  ownerEmail = $ownerEmail
  staffEmail = $staffEmail
  password = $password
  products = 1
  variants = 2
  customers = 2
  orders = 2
} | ConvertTo-Json
