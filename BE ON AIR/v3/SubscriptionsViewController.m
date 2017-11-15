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
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.96 alpha:1.0];
    self.tableView.tintColor = BLUE_COLOR;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerClass:[TitleCell class] forCellReuseIdentifier:titleCellIdentifier];
    [self.tableView registerClass:[TextCell class] forCellReuseIdentifier:textCellIdentifier];
    [self.tableView registerClass:[ButtonCell class] forCellReuseIdentifier:buttonCellIdentifier];
    
    if (self.modal) {
        UIBarButtonItem *closeButton = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"bar-button-close"] style:UIBarButtonItemStylePlain target:self action:@selector(closeAction)];
        self.navigationItem.rightBarButtonItem = closeButton;
    }
    
    [self setupHeader];
    [self setupFooter];
    
    self.formatter = [NSNumberFormatter new];
    self.formatter.formatterBehavior = NSDateFormatterBehavior10_4;
    self.formatter.numberStyle = kCFNumberFormatterCurrencyStyle;
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_SubscriptionStatusUpdated object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_PurchaseFailed object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_PurchaseCompeted object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_RestoreCompeted object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:AppStoreManager.sharedInstance.IAP_ProductsRecieved object:nil];
    
    
    if (AppStoreManager.sharedInstance.products.count == 0) {
        [AppStoreManager.sharedInstance fetchAvailableProducts];
    }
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


-(void) setupHeader {
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 100)];
    headerView.backgroundColor = [UIColor clearColor];
    
    UIButton *button1 = [UIButton buttonWithType:UIButtonTypeSystem];
    button1.frame = CGRectMake(15, 10, self.view.frame.size.width-30, 30);
    button1.titleLabel.font = [UIFont fontWithName:@"Roboto-Light" size:14];
    [button1 setTitle:SMLocalizedString(@"Manage subscription", nil) forState:UIControlStateNormal];
    [button1 setTintColor:BLUE_COLOR];
    button1.backgroundColor = [UIColor clearColor];
    [button1 addTarget:self action:@selector(openManageSubscriptionsLink) forControlEvents:UIControlEventTouchUpInside];
    [headerView addSubview:button1];
    
    self.tableView.tableHeaderView = headerView;
}

-(void) setupFooter {
    UIView *footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 90)];
    footerView.backgroundColor = [UIColor clearColor];
    
    UIButton *button1 = [UIButton buttonWithType:UIButtonTypeSystem];
    button1.frame = CGRectMake(15, 10, self.view.frame.size.width-30, 30);
    button1.titleLabel.font = [UIFont fontWithName:@"Roboto-Light" size:14];
    [button1 setTitle:SMLocalizedString(@"Privacy policy", nil) forState:UIControlStateNormal];
    [button1 setTintColor:BLUE_COLOR];
    button1.backgroundColor = [UIColor clearColor];
    [button1 addTarget:self action:@selector(openPrivacyPolicyLink) forControlEvents:UIControlEventTouchUpInside];
    [footerView addSubview:button1];
    
    UIButton *button2 = [UIButton buttonWithType:UIButtonTypeSystem];
    button2.frame = CGRectMake(15, 40, self.view.frame.size.width-30, 30);
    button2.titleLabel.font = [UIFont fontWithName:@"Roboto-Light" size:14];
    [button2 setTitle:SMLocalizedString(@"Terms of use", nil) forState:UIControlStateNormal];
    [button2 setTintColor:BLUE_COLOR];
    button2.backgroundColor = [UIColor clearColor];
    [button2 addTarget:self action:@selector(openTermsOfUseLink) forControlEvents:UIControlEventTouchUpInside];
    [footerView addSubview:button2];
    
    self.tableView.tableFooterView = footerView;
    
    
}

-(void) openManageSubscriptionsLink {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"itmss://buy.itunes.apple.com/WebObjects/MZFinance.woa/wa/manageSubscriptions"]];
}

-(void) openPrivacyPolicyLink{
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://beonairapp.com/privacy.html"]];
}

-(void) openTermsOfUseLink{
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://beonairapp.com/termsofuse.html"]];
}

-(void) purchaseAction:(UIButton *) sender{
    SKProduct *product = AppStoreManager.sharedInstance.products[sender.tag];
    NSLog(@"purchaseAction for product: %@", product.localizedTitle);
}

-(void) restoreAction {
    NSLog(@"restoreAction");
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
    return AppStoreManager.sharedInstance.products.count+5;
}


- (CGFloat) tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.row == 0) {
        return 100;
    }
    else if (indexPath.row == 10) {
        return 280;
    }
    return 44;
}




- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    // Intro Text
    if (indexPath.row == 0) {
        TextCell *cell = (TextCell*)[tableView dequeueReusableCellWithIdentifier:textCellIdentifier];
        if (cell == nil)
            cell = [[TextCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:textCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.text = SMLocalizedString(@"Unlock Speaker and Interpreter modes!\nYou will be able to create sessions and connect to others for simultaneous interpreting. Choose purchase options that fits your needs.", nil);
        cell.centered = YES;
        return cell;
    }
    
    // One-time purchase title
    else if (indexPath.row == 1) {
        TitleCell *cell = (TitleCell*)[tableView dequeueReusableCellWithIdentifier:titleCellIdentifier];
        if (cell == nil)
            cell = [[TitleCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:titleCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.title = SMLocalizedString(@"One-time purchase", nil);
        return cell;
    }
    
    // One-time purchase button
    else if (indexPath.row == 2) {
        ButtonCell *cell = (ButtonCell*)[tableView dequeueReusableCellWithIdentifier:buttonCellIdentifier];
        if (cell == nil)
            cell = [[ButtonCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:buttonCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:0];
        self.formatter.locale = product.priceLocale;
        NSString *combinedTitle = [NSString stringWithFormat:@"%@  %@", SMLocalizedString(@"Permanent license", nil),[self.formatter stringFromNumber:product.price]];
        cell.title = combinedTitle;
        cell.lightColor = YES;
        cell.button.tag = indexPath.row-2;
        [cell.button addTarget:self action:@selector(purchaseAction:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }
    
    // Renewable subscription title
    else if (indexPath.row == 3) {
        TitleCell *cell = (TitleCell*)[tableView dequeueReusableCellWithIdentifier:titleCellIdentifier];
        if (cell == nil)
            cell = [[TitleCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:titleCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.title = SMLocalizedString(@"Renewable subscription", nil);
        return cell;
    }
    
    // Renewable subscription buttons
    else if (indexPath.row > 3 && indexPath.row < 10) {
        ButtonCell *cell = (ButtonCell*)[tableView dequeueReusableCellWithIdentifier:buttonCellIdentifier];
        if (cell == nil)
            cell = [[ButtonCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:buttonCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        SKProduct *product = [AppStoreManager.sharedInstance.products objectAtIndex:indexPath.row-3];
        self.formatter.locale = product.priceLocale;
        NSString *combinedTitle = [NSString stringWithFormat:@"%@ / %@",[self.formatter stringFromNumber:product.price], [self renewIntervalName:product.productIdentifier]];
        cell.title = combinedTitle;
        cell.lightColor = YES;
        cell.button.tag = indexPath.row-3;
        [cell.button addTarget:self action:@selector(purchaseAction:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }
    
    // About subscriptions Text
    if (indexPath.row == 10) {
        TextCell *cell = (TextCell*)[tableView dequeueReusableCellWithIdentifier:textCellIdentifier];
        if (cell == nil)
            cell = [[TextCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:textCellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.text = SMLocalizedString(@"Please read about the auto-renewable nature of the subscription before buy it.\n• Payment will be charged to iTunes Account at confirmation of purchase.\n• Subscription automatically renews unless auto-renew is turned off at least 24-hours before the end of the current period.\n• Account will be charged for renewal within 24-hours prior to the end of the current period, and identify the cost of the renewal.\n• Subscriptions may be managed by the user and auto-renewal may be turned off by going to the user's Account Settings after purchase.\n• Any unused portion of a free trial period, if offered, will be forfeited when the user purchases a subscription to that publication, where applicable.", nil);
        return cell;
    }
    
    // Restore button
    ButtonCell *cell = (ButtonCell*)[tableView dequeueReusableCellWithIdentifier:buttonCellIdentifier];
    if (cell == nil)
        cell = [[ButtonCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:buttonCellIdentifier];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.title = SMLocalizedString(@"Restore purchases", nil);
    cell.lightColor = YES;
    [cell.button addTarget:self action:@selector(restoreAction) forControlEvents:UIControlEventTouchUpInside];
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
        return [NSString stringWithFormat:@"%@", SMLocalizedString(@"week", nil)];
    }
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.oneyear"]) {
        return [NSString stringWithFormat:@"%@", SMLocalizedString(@"year", nil)];
    }
    else if ([productId isEqualToString:@"com.speakermate.beonair.conferencesystem.onemonth"]) {
        return [NSString stringWithFormat:@"%@", SMLocalizedString(@"month", nil)];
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
