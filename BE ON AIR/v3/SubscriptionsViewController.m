//
//  SubscriptionsViewController.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 25.09.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "SubscriptionsViewController.h"
#import "LocalizationSystem.h"
#import "BeONAIR-Swift.h"
#import "Sharing.h"

@interface SubscriptionsViewController ()
@property (nonatomic, strong) NSArray *subscriptionsArray;
@end

@implementation SubscriptionsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.subscriptionsArray = AppStoreManager.sharedInstance.products;
    self.tableView.tintColor = BLUE_COLOR;
    self.title = SMLocalizedString(@"Subscription", nil);
}


#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.subscriptionsArray.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *cellIdentifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:cellIdentifier];
    
    cell.textLabel.textColor = [UIColor darkTextColor];
    cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:17];
    cell.detailTextLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:17];
    
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row];
    
    cell.textLabel.text = product.localizedTitle;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@", product.price] ;
    
    
    
    return cell;
}

#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [self.tableView deselectRowAtIndexPath:[self.tableView indexPathForSelectedRow] animated:YES];
    
    SKProduct *product = [self.subscriptionsArray objectAtIndex:indexPath.row];
    NSLog(@"Select product: %@", product.localizedTitle);
    
    [self.tableView reloadData];
    
}

@end
