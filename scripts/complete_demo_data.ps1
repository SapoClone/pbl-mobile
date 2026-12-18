$ErrorActionPreference = 'Stop'
$gateway = 'http://localhost:8080'
$password = 'Demo@123456'

function Api {
  param([string] $Method, [string] $Path, [string] $Token, [object] $Body, [hashtable] $ExtraHeaders)
  $headers = @{}
  if ($Token) { $headers.Authorization = "Bearer $Token" }
  if ($ExtraHeaders) { foreach ($key in $ExtraHeaders.Keys) { $headers[$key] = $ExtraHeaders[$key] } }
  $args = @{ Method=$Method; Uri="$gateway$Path"; Headers=$headers; ContentType='application/json' }
  if ($null -ne $Body) { $args.Body = $Body | ConvertTo-Json -Depth 10 -Compress }
  Invoke-RestMethod @args
}

$login = Api POST '/platform/api/v1/auth/email/login' '' @{ email='owner.demo@pbl.local'; password=$password }
$token = $login.accessToken
$context = Api GET '/platform/api/v1/tenants/current/context' $token
$tenantId = $context.tenant.id
$mainBranch = $context.branches | Where-Object code -eq 'CN01'
$secondBranch = $context.branches | Where-Object code -eq 'HC01'
$warehouses = Api GET '/inventory/api/v1/warehouses' $token
$mainWarehouse = $warehouses | Where-Object code -eq 'WH-MAIN'
$secondWarehouse = $warehouses | Where-Object code -eq 'WH-HC'
$variantsResponse = Api GET '/catalog/api/v1/variants?limit=100&page=1' $token
$variantM = $variantsResponse.data | Where-Object skuCode -eq 'PBL-TEE-M'
$variantL = $variantsResponse.data | Where-Object skuCode -eq 'PBL-TEE-L'

$staffLogin = Api POST '/platform/api/v1/auth/email/login' '' @{
  email='staff.demo@pbl.local'; password=$password; tenantId=$tenantId
}
$staffToken = $staffLogin.accessToken

Api POST '/inventory/api/v1/stock-receipts' $token @{
  warehouseId=$mainWarehouse.id; autoPost=$true
  items=@(
    @{skuId=$variantM.variantId;qty='30';unitCost=85000},
    @{skuId=$variantL.variantId;qty='8';unitCost=90000}
  )
} | Out-Null
Api POST '/inventory/api/v1/stock-receipts' $token @{
  warehouseId=$secondWarehouse.id; autoPost=$true
  items=@(
    @{skuId=$variantM.variantId;qty='12';unitCost=85000},
    @{skuId=$variantL.variantId;qty='3';unitCost=90000}
  )
} | Out-Null
Api POST '/inventory/api/v1/stock-thresholds' $token @{
  branchId=$secondBranch.id;variantId=$variantL.variantId;minQuantity=5
} | Out-Null

$tag = Api POST '/customer/api/v1/customer-tags' $token @{name='demo-customer'}
$customerA = Api POST '/customer/api/v1/customers' $token @{
  name='Demo Customer One';phone='0901000001';email='customer.one@pbl.local'
  tagIds=@($tag.id);loyalty=@{enabled=$true;initialPoints=100}
}
Api POST '/customer/api/v1/customers' $staffToken @{
  name='Demo Customer Two';phone='0901000002';email='customer.two@pbl.local'
} | Out-Null

Api GET '/sales/api/v1/sales-channels' $staffToken | Out-Null
$registers = Api GET "/sales/api/v1/registers?branchId=$($mainBranch.id)" $staffToken
$shift = Api POST '/sales/api/v1/shifts' $staffToken @{
  registerId=$registers.data[0].id;openingCash=1000000
}

$checkoutKey = [guid]::NewGuid().ToString()
Api POST '/sales/api/v1/pos/checkout' $staffToken @{
  idempotencyKey=$checkoutKey;branchId=$mainBranch.id;warehouseId=$mainWarehouse.id
  shiftId=$shift.id;customerId=$customerA.id
  lines=@(@{variantId=$variantM.variantId;qty=2})
  tenders=@(@{method='CASH';amount=318000;tenderedCash=350000})
} | Out-Null

Api POST '/sales/api/v1/orders/omnichannel' $token @{
  branchId=$secondBranch.id;warehouseId=$secondWarehouse.id;channelType='ONLINE'
  sourceConnectionId='pbl-demo-web';externalOrderId='DEMO-WEB-001';customerId=$customerA.id
  lines=@(@{variantId=$variantL.variantId;qty=1});shippingFee=30000;autoConfirm=$true
} | Out-Null

@{
  tenant=$context.tenant.name;tenantId=$tenantId
  owner='owner.demo@pbl.local';staff='staff.demo@pbl.local';password=$password
  stock=(Api GET '/inventory/api/v1/stock/summary' $token)
  customers=(Api GET '/customer/api/v1/customers/summary' $token)
  orders=(Api GET '/sales/api/v1/orders/summary' $token)
} | ConvertTo-Json -Depth 8
