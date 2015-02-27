//
//  VoteDetailsView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 20.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "VoteDetailsView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

@implementation VoteDetailsView_iPad
@synthesize answerType, voteDetailsArray, questionText;
#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = SMLocalizedString(@"Voting details", nil);
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    
    if (IS_NOT_IOS7) {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
    [self.navigationItem setBackBarButtonItem:backButtonItem];
    }
    
    answerTypeArray = [[NSArray alloc] initWithObjects:
                       SMLocalizedString(@"Answered yea", nil),
                       SMLocalizedString(@"Answered nay", nil),
                       SMLocalizedString(@"Abstained", nil),
                       nil];
    
    answerColorArray = [[NSArray alloc] initWithObjects:
                        [UIColor colorWithRed:0.1 green:0.6 blue:0.2 alpha:1],
                        [UIColor colorWithRed:0.75 green:0.03 blue:0.07 alpha:1],
                        [UIColor colorWithRed:0.04 green:0.4 blue:0.85 alpha:1],
                        nil];
    
    yesArray = [[NSMutableArray alloc] init];
    noArray = [[NSMutableArray alloc] init];
    refrainArray = [[NSMutableArray alloc] init];
    
    //voteDetailsArray = [[NSArray alloc] init];
    
}

-(void) viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    self.contentSizeForViewInPopover = CGSizeMake(320, 420);
}


#pragma mark -
#pragma mark METHODS

-(void) reloadData: (NSArray *) newArray
{    
    voteDetailsArray = newArray;
    
    [yesArray removeAllObjects];
    [noArray removeAllObjects];
    [refrainArray removeAllObjects];

    for (int i = 0; i<[voteDetailsArray count]; i++) {
        NSDictionary *currentAnswer = [voteDetailsArray objectAtIndex:i];
        NSInteger answerID = [[currentAnswer objectForKey:@"answer"] integerValue];
        if (answerID == 0) {
            [yesArray addObject:currentAnswer];
        }
    }
    for (int i = 0; i<[voteDetailsArray count]; i++) {
        NSDictionary *currentAnswer = [voteDetailsArray objectAtIndex:i];
        NSInteger answerID = [[currentAnswer objectForKey:@"answer"] integerValue];
        if (answerID == 1) {
            [noArray addObject:currentAnswer];
        }
    }
    for (int i = 0; i<[voteDetailsArray count]; i++) {
        NSDictionary *currentAnswer = [voteDetailsArray objectAtIndex:i];
        NSInteger answerID = [[currentAnswer objectForKey:@"answer"] integerValue];
        if (answerID == 2) {
            [refrainArray addObject:currentAnswer];
        }
    }
    
    // setup headers
    [yesArray insertObject:[answerTypeArray objectAtIndex:0] atIndex:0];
    [noArray insertObject:[answerTypeArray objectAtIndex:1] atIndex:0];
    [refrainArray insertObject:[answerTypeArray objectAtIndex:2] atIndex:0];
    
    [voteDetailsTable reloadData];
}

#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (!answerType) {
        return ([answerTypeArray count]-1);
    }
    return [answerTypeArray count];
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return [yesArray count];
    }
    if (section == 1) {
        return [noArray count];
    }
    return [refrainArray count];
}


- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    return 20;
}

-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return nil;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight =0.0f;
    
    if (indexPath.row == 0) {
        rowHeight = 28;
    }
    else {
        rowHeight = 38;
    }
    
    return rowHeight;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
    static NSString *MyIdentifier = @"MyIdentifier";
    CellVoteDetails *cell = (CellVoteDetails *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellVoteDetails" owner:self options:nil];
        cell = cellVoteDetails;
    }
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    
    [cell hideHeader:YES];
    [cell hideName:NO];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            cell.backgroundColor = [answerColorArray objectAtIndex:indexPath.section];
            [cell hideHeader:NO];
            [cell hideName:YES];
            [cell setHeader:[yesArray objectAtIndex:0]];
        }
        else {
            NSDictionary *currentUser = [yesArray objectAtIndex:indexPath.row];
            NSString *userName = [currentUser objectForKey:@"name"];
            [cell setName:userName];
        }
    }
    if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            cell.backgroundColor = [answerColorArray objectAtIndex:indexPath.section];
            [cell hideHeader:NO];
            [cell hideName:YES];
            [cell setHeader:[noArray objectAtIndex:0]];
        }
        else {
            NSDictionary *currentUser = [noArray objectAtIndex:indexPath.row];
            NSString *userName = [currentUser objectForKey:@"name"];
            [cell setName:userName];
        }
    }
    if (indexPath.section == 2) {
        if (indexPath.row == 0) {
            cell.backgroundColor = [answerColorArray objectAtIndex:indexPath.section];
            [cell hideHeader:NO];
            [cell hideName:YES];
            [cell setHeader:[refrainArray objectAtIndex:0]];
        }
        else {
            NSDictionary *currentUser = [refrainArray objectAtIndex:indexPath.row];
            NSString *userName = [currentUser objectForKey:@"name"];
            [cell setName:userName];
        }
    }
    
	return cell;
}


#pragma mark Table view delegate





#pragma mark -
#pragma mark OTHER

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

@end

