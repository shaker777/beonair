//
//  SubscriptionsViewController.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 25.09.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "SubscriptionsViewController.h"
#import "LocalizationSystem.h"
#import "Sharing.h"
#import "MBProgressHUD.h"


@interface SubscriptionsViewController ()
@property (nonatomic, strong) NSArray *subscriptionsArray;
@property (nonatomic, strong) NSNumberFormatter *formatter;
@end

@implementation SubscriptionsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.subscriptionsArray = AppStoreManager.sharedInstance.products;
    self.tableView.tintColor = BLUE_COLOR;
    self.title = SMLocalizedString(@"Subscription", nil);
    
    if (self.modal) {
        UIBarButtonItem *closeButton = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"bar-button-close"] style:UIBarButtonItemStylePlain target:self action:@selector(closeAction)];
        self.navigationItem.rightBarButtonItem = closeButton;
    }
    
    self.formatter = [NSNumberFormatter new];
    self.formatter.formatterBehavior = NSDateFormatterBehavior10_4;
    self.formatter.numberStyle = kCFNumberFormatterCurrencyStyle;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_SubscriptionStatusUpdated object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_PurchaseFailed object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_PurchaseCompeted object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_RestoreCompeted object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_ProductsRecieved object:nil];
    
    if (self.subscriptionsArray.count == 0) {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
    }
    
}

- (void) closeAction {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void) refresh {
    dispatch_async(dispatch_get_main_queue(), ^(void) {

        [MBProgressHUD hideHUDForView:self.view animated:YES];
        if (self.subscriptionsArray.count == 0) {
            self.subscriptionsArray = AppStoreManager.sharedInstance.products;
        }
        [self.tableView reloadData];
    });
}

-(void) viewDidDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.subscriptionsArray.count == 0) {
        return 0;
    }
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 2) {
        return self.subscriptionsArray.count-1;}
    return 1;
}

- (NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 1) {
        return SMLocalizedString(@"One-time purchase", nil);
    }
    else if (section == 2) {
        return SMLocalizedString(@"Subscription plan", nil);
    }
    
    return nil;
}

- (CGFloat) tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    //if (indexPath.section == 0) {
    //    return 80;}
    return 42;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    // Current plan
    if (indexPath.section == 0) {
        static NSString *cellIdentifier = @"CellCurrent";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil)
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
        
        cell.textLabel.textColor = [UIColor darkTextColor];
        cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        cell.textLabel.text = SMLocalizedString(@"No active subscription", nil);
        if ([AppStoreManager.sharedInstance stateFromKeychain]) {
            cell.textLabel.text = SMLocalizedString(@"Subscription is active", nil);
        }
        return cell;
        
    }
    // Products
    else if (indexPath.section == 1) {
        static NSString *cellIdentifier = @"CellProduct";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil)
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellIdentifier];
    
        cell.textLabel.textColor = [UIColor darkTextColor];
        cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        cell.detailTextLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
    
        cell.selectionStyle = UITableViewCellSelectionStyleGray;
        cell.accessoryType = UITableViewCellAccessoryNone;
    
        SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row];
        
        cell.textLabel.text = product.localizedTitle;
        
        self.formatter.locale = product.priceLocale;
        
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%@", [self.formatter stringFromNumber:product.price]];
        
        return cell;
    }
    
    else if (indexPath.section == 2) {
        static NSString *cellIdentifier = @"CellProduct";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil)
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellIdentifier];
        
        cell.textLabel.textColor = [UIColor darkTextColor];
        cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        cell.detailTextLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        
        cell.selectionStyle = UITableViewCellSelectionStyleGray;
        cell.accessoryType = UITableViewCellAccessoryNone;
        
        SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row+1];
        
        cell.textLabel.text = product.localizedTitle;
        
        self.formatter.locale = product.priceLocale;
        
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%@", [self.formatter stringFromNumber:product.price]];
        
        return cell;
    }
    
    // Restore
    static NSString *cellIdentifier = @"CellRestore";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    
    cell.textLabel.textColor = [UIColor darkTextColor];
    cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:17];
    
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.textLabel.text = SMLocalizedString(@"Restore purchases", nil);
    return cell;
}

#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [self.tableView deselectRowAtIndexPath:[self.tableView indexPathForSelectedRow] animated:YES];
    if (indexPath.section == 1 ) {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row];
        NSLog(@"Select product: %@", product.localizedTitle);
        [[AppStoreManager sharedInstance] purchaseProductWithProductId:product.productIdentifier];
    }
    else if (indexPath.section == 2 ) {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row+1];
        NSLog(@"Select product: %@", product.localizedTitle);
        [[AppStoreManager sharedInstance] purchaseProductWithProductId:product.productIdentifier];
    }
    else if (indexPath.section == 3) {
        NSLog(@"Restore");
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        [[AppStoreManager sharedInstance] restoreSubscription];
    }
    
}

@end
