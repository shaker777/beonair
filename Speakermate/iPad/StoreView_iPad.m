//
//  StoreView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 23.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "StoreView_iPad.h"

@interface StoreView_iPad ()

@end

@implementation StoreView_iPad

@synthesize  header;


#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = header;
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    UIBarButtonItem *saveButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(close)];
    self.navigationItem.rightBarButtonItem = saveButtonItem;
    
   
    itemsArray = [NSArray arrayWithObjects:
                  NSLocalizedString(@"Listener pack", nil),
                  NSLocalizedString(@"Speaker pack", nil),
                  NSLocalizedString(@"Full version", nil),
                  nil];
    
    NSString *desc1_1 = NSLocalizedString(@"record broadcasts", nil);
    NSString *desc1_2 = NSLocalizedString(@"export to dropbox and e-mail", nil);
    NSString *desc1_3 = NSLocalizedString(@"send messages", nil);
    
    
    
    NSString *desc2_1 = NSLocalizedString(@"create password protected streams", nil);
    NSString *desc2_2 = NSLocalizedString(@"receive messages", nil);
    NSString *desc2_3 = NSLocalizedString(@"create votings", nil);
    NSString *desc2_4 = NSLocalizedString(@"save streams", nil);
    NSString *desc2_5 = NSLocalizedString(@"export to dropbox and e-mail", nil);
    NSString *desc2_6 = NSLocalizedString(@"forbid remote recording", nil);
    
    NSString *desc3_1 = NSLocalizedString(@"unlock all features of app", nil);
    
    NSString *desc1 = [NSString stringWithFormat:@"<li>%@<li>%@<li>%@", desc1_1, desc1_2, desc1_3];
    NSString *desc2 = [NSString stringWithFormat:@"<li>%@<li>%@<li>%@<li>%@<li>%@<li>%@", desc2_1, desc2_2, desc2_3, desc2_4, desc2_5, desc2_6];
    NSString *desc3 = [NSString stringWithFormat:@"<li>%@", desc3_1];
    
    itemsDescriptonArray = [NSArray arrayWithObjects:
                            desc1, desc2, desc3, nil];
    

}


#pragma mark -
#pragma mark METHODS

- (void)close
{
	[self dismissModalViewControllerAnimated:YES];
  
}




#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight = 80;
    
    if (indexPath.section == 0) {
        rowHeight = 120;
    }
    if (indexPath.section == 1) {
        rowHeight = 180;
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
    
    //BOOL status = [[NSUserDefaults standardUserDefaults] boolForKey:@"full_version"];
    BOOL status = NO;
    [cell setupButton];
    [cell setStatus:status];
    [cell setItemName:[itemsArray objectAtIndex:indexPath.section]];
    [cell setItemDescription:[itemsDescriptonArray objectAtIndex:indexPath.section]];
    
	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [itemsTable deselectRowAtIndexPath:[itemsTable indexPathForSelectedRow] animated:YES];
    
    
}



#pragma mark -
#pragma mark OTHER

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

@end
