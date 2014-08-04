//
//  StoreView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "StoreView_iPhone.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation StoreView_iPhone
@synthesize delegate, header;
@synthesize hud = _hud;


#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = header;
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    if (IS_NOT_IOS7)
    {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
        [self.navigationItem setBackBarButtonItem:backButtonItem];
    }
    [restoreButton setBackgroundImage:[[UIImage imageNamed:@"button-start.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    restoreButton.titleLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:22];
    restoreButton.titleLabel.textColor = [UIColor whiteColor];

    restoreButton.titleLabel.shadowOffset = CGSizeMake (0,0);
    restoreButton.titleLabel.shadowColor = [UIColor blackColor];
    [restoreButton setTitle:SMLocalizedString(@"Restore purchases", nil) forState:UIControlStateNormal];

    
    itemsArray = [NSArray arrayWithObjects:
                                        SMLocalizedString(@"Listener Pack", nil),
                                        SMLocalizedString(@"Speaker Pack", nil),
                                        SMLocalizedString(@"Full version + Interpreter mode", nil),
                                        nil];
    
    NSString *desc1_1 = SMLocalizedString(@"record streams", nil);
    NSString *desc1_2 = SMLocalizedString(@"export to Dropbox and e-mail", nil);
    NSString *desc1_3 = SMLocalizedString(@"send messages", nil);
    
    
    
    NSString *desc2_1 = SMLocalizedString(@"create password protected streams", nil);
    NSString *desc2_3 = SMLocalizedString(@"create votings", nil);
    NSString *desc2_4 = SMLocalizedString(@"save streams", nil);
    NSString *desc2_5 = SMLocalizedString(@"export to Dropbox and e-mail", nil);
    NSString *desc2_6 = SMLocalizedString(@"forbid remote recording", nil);
    
    
    NSString *desc3_1 = SMLocalizedString(@"unlock all features of app", nil);
    NSString *desc3_2 = SMLocalizedString(@"simultaneous interpreter mode", nil);
    
    NSString *desc1 = [NSString stringWithFormat:@"<li>%@<li>%@<li>%@", desc1_1, desc1_2, desc1_3];
    NSString *desc2 = [NSString stringWithFormat:@"<li>%@<li>%@<li>%@<li>%@<li>%@", desc2_1, desc2_3, desc2_4, desc2_5, desc2_6];
    NSString *desc3 = [NSString stringWithFormat:@"<li>%@<li>%@", desc3_1, desc3_2];
    
    itemsDescriptonArray = [NSArray arrayWithObjects:
                            desc1, desc2, desc3, nil];
     
    itemsTable.tableFooterView = footerView;
    
    self.hud = [MBProgressHUD showHUDAddedTo:self.navigationController.view animated:YES];
    _hud.labelText = SMLocalizedString(@"Loading...", nil);

    [self loadProducts];
    
    //restoreCounter = 0;
}

- (void)viewWillAppear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(productPurchased:) name:IAPHelperProductPurchasedNotification object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(dismissHud) name:@"IAPHelperNotification" object:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}



#pragma mark -
#pragma mark METHODS

- (void)done
{
	[self.delegate storeViewController:self didStore:YES];
}


- (void)productPurchased:(NSNotification *)notification {
    
    NSString * productIdentifier = notification.object;
    [_products enumerateObjectsUsingBlock:^(SKProduct * product, NSUInteger idx, BOOL *stop) {
        if ([product.productIdentifier isEqualToString:productIdentifier]) {
            [itemsTable reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:0 inSection:idx]] withRowAnimation:UITableViewRowAnimationFade];
            *stop = YES;
        }
    }];
    
}

-(void) loadProducts
{
    _products = nil;
    [[BeonairIAPHelper sharedInstance] requestProductsWithCompletionHandler:^(BOOL success, NSArray *products) {
        if (success) {
            //_products = products;
            _products = [products sortedArrayUsingComparator:^(id a, id b) {
                NSDecimalNumber *first = [(SKProduct*)a price];
                NSDecimalNumber *second = [(SKProduct*)b price];
                return [first compare:second];
            }];
            [itemsTable reloadData];
            [self dismissHud];
            //[MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
            //self.hud = nil;
        }
        else {
            [self dismissHud];
        }
        //[self.refreshControl endRefreshing];
        //NSLog(@"count of products: %i", _products.count);
    }];
}



- (IBAction)buyButtonTapped:(id)sender {
    
    UIButton *buyButton = (UIButton *)sender;
    SKProduct *product = _products[buyButton.tag];
    
    //NSLog(@"Покупаем %@...", product.productIdentifier);
    [[BeonairIAPHelper sharedInstance] buyProduct:product];
    
}

- (IBAction) restorePurchases:(id)sender
{
    //NSLog(@"Restore purchases");
    
    self.hud = [MBProgressHUD showHUDAddedTo:self.navigationController.view animated:YES];
    _hud.labelText = SMLocalizedString(@"Restore purchases", nil);
    /*
    restoreProgressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    restoreProgressView.progressImage = [[UIImage imageNamed:@"voting-progress-blue.png"]
                                         resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    restoreProgressView.trackImage = [[UIImage imageNamed:@"voting-progress-white.png"]
                                      resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    
    _hud.customView = restoreProgressView;
    _hud.mode = MBProgressHUDModeCustomView;
     */
    [[BeonairIAPHelper sharedInstance] restoreCompletedTransactions];    
}

/*
- (void) updateRestoreProgress
{
    restoreCounter = restoreCounter + 1;
    [restoreProgressView setProgress:(float) restoreCounter/3 animated:YES];
    if (restoreCounter == 3) {
        [self dismissHud];
    }
}
*/

- (void) dismissHud
{
    [MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
    self.hud = nil;
}



#pragma mark -
#pragma mark TABLE

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    float headerHeight= 8;
    /*
    if (IS_IOS7_AND_UP) {
        if (section == 0) {
            headerHeight = 4;
        }
        else {
            headerHeight = 8;
        }
    }
     */
    return headerHeight;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight = 130;
    
    if (indexPath.section == 0) {
        rowHeight = 120;
    }
    if (indexPath.section == 1) {
        rowHeight = 160;
    }

    return rowHeight;
}

/*
- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section
{
    
    CGRect frame = CGRectMake(0, 0, 320, 15);
    UIImageView* shadowView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"shadow.png"]];
    shadowView.frame = frame;
    return shadowView;
     
}
*/

// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
    static NSString *MyIdentifier = @"MyIdentifier";	
    CellStore *cell = (CellStore *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellStore" owner:self options:nil];
        cell = cellStore;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    
    SKProduct * product = (SKProduct *) _products[indexPath.section];
    
    NSNumberFormatter *numberFormatter = [[NSNumberFormatter alloc] init];
    [numberFormatter setFormatterBehavior:NSNumberFormatterBehavior10_4];
    [numberFormatter setNumberStyle:NSNumberFormatterCurrencyStyle];
    [numberFormatter setLocale:product.priceLocale];
    NSString *formattedString = [numberFormatter stringFromNumber:product.price];
    
    [cell setItemPrice:formattedString];
    
    if ([[BeonairIAPHelper sharedInstance] productPurchased:product.productIdentifier]) {
        [cell setStatus:YES];
    } else {
        [cell setStatus:NO];
    }
    
    //cell.textLabel.text = product.localizedTitle;
    
    //BOOL status = [[NSUserDefaults standardUserDefaults] boolForKey:@"full_version"];
    //BOOL status = NO;
    [cell setupButton:(int)indexPath.section];
    //[cell setStatus:status];
    [cell setItemName:[itemsArray objectAtIndex:indexPath.section]];
    [cell setItemDescription:[itemsDescriptonArray objectAtIndex:indexPath.section]];
    [cell setupView:NO];
    if (indexPath.section == 2) {
        [cell setupView:YES];
    }
     
	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
  
}



#pragma mark -
#pragma mark OTHER

- (void)viewDidUnload
{
    [super viewDidUnload];
    //restoreCounter= 0;
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

@end
