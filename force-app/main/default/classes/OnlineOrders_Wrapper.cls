/*********************************************************************************************************************
* Author	:Frederik Kastrup Nissen
* Date		:27 February, 2018
* Purpose	:Wrapper class used to for sending Online Orders data to JS controller in Online Orders component
* 		
* 	Modified By 		Date			Purpose
*	----------------------------------------------------------------------------
*	Srinath Vallab		7 Sep 2018		Modified the parsing for the JSON format
*	----------------------------------------------------------------------------
********************************************************************************************************************/
public class OnlineOrders_Wrapper {

	public class Products {
	}

	public class PhysicalProductOrders {
		public String productName;
		public String variantId;
		public Subsidy subsidy;
		public Boolean appleDep;
		public String subscriptionProductName;
		public String subscriptionPhoneNo;
		public Double listPrice;
	}

	public class Discount {
		public Integer discountPercentage;
		public Integer agreementLength;
		public Integer agreementVolume;
	}

	public class CustomerOrder {
		public List<AccountOrders> accountOrders;
        public String orderReferenceNo;
        public string requestedDeliveryDate;
	}

	public class Product {
		public Boolean payer;
		public Boolean user;
		public Integer payerAccountNo;
		public Boolean recommended;
		public List<Products> productRelations;
		public String productName;
		public String productCode;
		public List<Prices> prices;
		public Boolean pairBondingRequiredForUpgrade;
		public Boolean portedProductInd;
		public Boolean owner;
	}

	public class Subsidy {
		public Boolean preferred;
		public Integer agreementLength;
		public Double subsidy;
		public Integer databaseKey;
	}

	public class ProductOrders {
		public Product product;
	}

	public class AccountOrders {
		public List<SubscriptionOrders> subscriptionOrders;
		public List<PhysicalProductOrders> physicalProductOrders;
        public String physicalProductVoucher;
        public Decimal physicalProductVoucherAmount;
	}

	public class SubscriptionOrders {
		public Subscription subscription;
		public List<ProductOrders> productOrders;
		public String action;
	}

	public class Prices {
		public Boolean freeForSelfService;
		public String eventCode;
		public Double rate;
		public String priceType;
		public Double rateExclVat;
	}

	public class PhysicalProductOrders_Z {
		public Boolean terminateExistingBroadband;
		public CustomerOrder customerOrder;
		public String orderReferenceNo;
		public String requestedDeliveryDate;
		public Discount discount;
	}

	public String cvr;
	public List<PhysicalProductOrders_Z> physicalProductOrders;

	public class Subscription {
		public Boolean pendingInOSM;
		public Boolean foundInWholesale;
		public Boolean paysForAccount;
		public String subscriptionId;
		public List<Products> products;
		public Integer parentAccountNo;
		public Boolean employee;
		public Boolean pending;
		public Boolean subscribedToAutoRefill;
	}

	
	public static OnlineOrders_Wrapper parse(String json) {
		return (OnlineOrders_Wrapper) System.JSON.deserialize(json, OnlineOrders_Wrapper.class);
	}
}