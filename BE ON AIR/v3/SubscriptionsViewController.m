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
#import "ButtonCell.h"
#import "TextCell.h"
#import "TitleCell.h"

static NSString *titleCellIdentifier = @"TitleCell";
static NSString *textCellIdentifier = @"TextCell";
static NSString *buttonCellIdentifier = @"ButtonCell";

@interface SubscriptionsViewController ()
@property (nonatomic, strong) NSNumberFormatter *formatter;

@end

@implementation SubscriptionsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = SMLocalizedString(@"Store", nil);
    
    self.tableView.tintColor = BLUE_COLOR;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerClass:[TitleCell class] forCellReuseIdentifier:titleCellIdentifier];
    [self.tableView registerClass:[TextCell class] forCellReuseIdentifier:textCellIdentifier];
    [self.tableView registerClass:[ButtonCell class] forCellReuseIdentifier:buttonCellIdentifier];
    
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
    
    
    //AppStoreManager.sharedInstance.products
}

- (void) closeAction {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void) refresh {
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        [MBProgressHUD hideHUDForView:self.view animated:YES];
        [self.tableView reloadData];
    });
}

-(void) viewDidDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (AppStoreManager.sharedInstance.products.count == 0) {
        return 0;
    }
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    //if (section == 2) {
    //    return AppStoreManager.sharedInstance.products.count-1;}
    return 2;
}

/*
- (NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 1) {
        return SMLocalizedString(@"One-time purchase", nil);
    }
    else if (section == 2) {
        return SMLocalizedString(@"Subscription plan", nil);
    }
    
    return nil;
}
*/

- (CGFloat) tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    /*
    if (indexPath.section == 0 || indexPath.section == 3) {
        return 40;
    }
    */
    return 60;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    TitleCell *cell = (TitleCell*)[tableView dequeueReusableCellWithIdentifier:titleCellIdentifier];
    if (cell == nil)
        cell = [[TitleCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:titleCellIdentifier];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    cell.title = SMLocalizedString(@"One-time purchase", nil);
    
    return cell;
    
    /*
    // Current plan
    if (indexPath.section == 0) {
        
        TitleCell *cell = (TitleCell*)[tableView dequeueReusableCellWithIdentifier:titleCellIdentifier];
        if (cell == nil)
            cell = [[TitleCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:titleCellIdentifier];
    
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        cell.title = SMLocalizedString(@"No active subscription", nil);
        if ([AppStoreManager.sharedInstance stateFromKeychain]) {
            cell.title = SMLocalizedString(@"Subscription is active", nil);
        }
        return cell;
        
    }
    // Products
    else if (indexPath.section == 1) {
        static NSString *cellIdentifier = @"CellProduct";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil)
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    
        //cell.detailTextLabel.font = [UIFont boldSystemFontOfSize:15];
    
        cell.selectionStyle = UITableViewCellSelectionStyleGray;
    
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:indexPath.row];
        self.formatter.locale = product.priceLocale;
        
        
        cell.textLabel.numberOfLines = 0;
        cell.textLabel.lineBreakMode = kCTLineBreakByWordWrapping;
        
        NSAttributedString *titleString = [[NSMutableAttributedString alloc]initWithString:product.localizedTitle attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        NSAttributedString *breakString = [[NSMutableAttributedString alloc]initWithString:@"\n" attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        NSAttributedString *subtitleString = [[NSMutableAttributedString alloc]initWithString:@"Foo" attributes:@{ NSFontAttributeName: [UIFont systemFontOfSize:13], NSForegroundColorAttributeName:[UIColor grayColor]}];
        
        NSAttributedString *priceString = [[NSMutableAttributedString alloc]initWithString:[self.formatter stringFromNumber:product.price] attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        
        NSMutableAttributedString *combinedTitle = [NSMutableAttributedString new];
        [combinedTitle appendAttributedString:titleString];
        [combinedTitle appendAttributedString:breakString];
        [combinedTitle appendAttributedString:subtitleString];
        [combinedTitle appendAttributedString:breakString];
        [combinedTitle appendAttributedString:priceString];
        
        cell.textLabel.attributedText = combinedTitle;
        
        
        
        //cell.detailTextLabel.text = [NSString stringWithFormat:@"%@", [self.formatter stringFromNumber:product.price]];
        
        return cell;
    }
    
    else if (indexPath.section == 2) {
        static NSString *cellIdentifier = @"CellProduct";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil)
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
        
        //cell.detailTextLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:15];
        
        cell.selectionStyle = UITableViewCellSelectionStyleGray;
        
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:indexPath.row+1];
        self.formatter.locale = product.priceLocale;
        
        cell.textLabel.numberOfLines = 0;
        cell.textLabel.lineBreakMode = kCTLineBreakByWordWrapping;
        
        NSAttributedString *titleString = [[NSMutableAttributedString alloc]initWithString:product.localizedTitle attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        NSAttributedString *breakString = [[NSMutableAttributedString alloc]initWithString:@"\n" attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        
        NSString *subTitle = [NSString stringWithFormat:@"%@. %@ %@", @"Foo",@"Foo", [self renewIntervalName:product.productIdentifier]];
        
        NSAttributedString *subtitleString = [[NSMutableAttributedString alloc]initWithString:subTitle attributes:@{ NSFontAttributeName: [UIFont systemFontOfSize:13], NSForegroundColorAttributeName:[UIColor grayColor]}];
        
        NSAttributedString *priceString = [[NSMutableAttributedString alloc]initWithString:[self.formatter stringFromNumber:product.price] attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15], NSForegroundColorAttributeName:[UIColor darkTextColor]}];
        
        NSMutableAttributedString *combinedTitle = [NSMutableAttributedString new];
        [combinedTitle appendAttributedString:titleString];
        [combinedTitle appendAttributedString:breakString];
        [combinedTitle appendAttributedString:subtitleString];
        [combinedTitle appendAttributedString:breakString];
        [combinedTitle appendAttributedString:priceString];
        
        cell.textLabel.attributedText = combinedTitle;

    
        
        //cell.detailTextLabel.text = [NSString stringWithFormat:@"%@", [self.formatter stringFromNumber:product.price]];
        
        return cell;
    }
    
    // Restore
    TitleCell *cell = (TitleCell*)[tableView dequeueReusableCellWithIdentifier:titleCellIdentifier];
    if (cell == nil)
        cell = [[TitleCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:titleCellIdentifier];

    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.title = SMLocalizedString(@"Restore purchases", nil);
    return cell;
     
     */
}

#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [self.tableView deselectRowAtIndexPath:[self.tableView indexPathForSelectedRow] animated:YES];
    /*
    if (indexPath.section == 1 ) {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:indexPath.row];
        NSLog(@"Select product: %@", product.localizedTitle);
        [[AppStoreManager sharedInstance] purchaseProductWithProductId:product.productIdentifier];
    }
    else if (indexPath.section == 2 ) {
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:indexPath.row+1];
        NSLog(@"Select product: %@", product.localizedTitle);
        [[AppStoreManager sharedInstance] purchaseProductWithProductId:product.productIdentifier];
    }
    else if (indexPath.section == 3) {
        NSLog(@"Restore");
        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        [[AppStoreManager sharedInstance] restoreSubscription];
    }
    */
}

- (NSString *) renewIntervalName: (NSString *) productId {
    
    if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.oneweek"]) {
        return [NSString stringWithFormat:@"1 %@", SMLocalizedString(@"week", nil)];
    }
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.oneyear"]) {
        return [NSString stringWithFormat:@"1 %@", SMLocalizedString(@"year", nil)];
    }
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.onemonth"]) {
        return [NSString stringWithFormat:@"1 %@", SMLocalizedString(@"month", nil)];
    }
    
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.twomonths"]) {
        return [NSString stringWithFormat:@"2 %@", SMLocalizedString(@"months", nil)];
    }
    
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.threemonths"]) {
        return [NSString stringWithFormat:@"3 %@", SMLocalizedString(@"months", nil)];
    }
    
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.sixmonths"]) {
        return [NSString stringWithFormat:@"6 %@", SMLocalizedString(@"months", nil)];
    }
    
    return nil;
}

@end
