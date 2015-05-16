//
//  VoteView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 19.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "VoteView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)
#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

@implementation VoteView_iPad
@synthesize delegate, numberOfListenersCount, broadcastTitleString;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = SMLocalizedString(@"Voting", nil);
    
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    //[self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    
    if (IS_NOT_IOS7) {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }
    
    voteArray = [NSArray arrayWithObjects:  SMLocalizedString(@"Voting results", nil),
                 SMLocalizedString(@"Enter question", nil),
                 SMLocalizedString(@"Anonymous voting", nil),
                 SMLocalizedString(@"Yea/Nay", nil),
                 SMLocalizedString(@"Yea/Nay/Abstain", nil), nil];
    
    voteTable.backgroundColor = [UIColor clearColor];
    voteTable.tintColor = BLUE_COLOR;
    
    [startButton setBackgroundImage:[[UIImage imageNamed:@"button-start.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    startButton.titleLabel.shadowOffset = CGSizeMake (0,-1);
    startButton.titleLabel.shadowColor = [UIColor blackColor];
    [startButton setTitle:SMLocalizedString(@"START", nil) forState:UIControlStateNormal];
    
    votingActive = NO;
    
    voteTable.tableFooterView = footerView;
    
    votingID= 0;
    anonymous = NO;
    answerType = NO;
    questionText = @"";
        
    voteResultView_iPad = [[VoteResultView_iPad alloc] initWithNibName:@"VoteResultView_iPad" bundle:[NSBundle mainBundle]];
    //voteResultView_iPad.view.frame = CGRectMake(0, 0, 320, 420);
    voteResultView_iPad.delegate = self;
    
}

-(void) viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    self.contentSizeForViewInPopover = CGSizeMake(320, 420);
}

#pragma mark -
#pragma mark METHODS

- (void) updateVotingResult:(NSDictionary *) newAnswer
{    
    [voteResultView_iPad updateVote:newAnswer];
}

- (void) updateNumberOfListeners
{
    voteResultView_iPad.numberOfListenersCount = numberOfListenersCount;
    [voteTable reloadData];
    //[voteResultView_iPad updateNumberOfListeners];
}

- (void)sendVotingResultData:(NSDictionary *) newVotingResultData
{
    [self.delegate sendVotingResult:newVotingResultData];
}

- (void)textViewDidChange:(UITextView *)textView
{
    questionText = textView.text;
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    
    if([text isEqualToString:@"\n"]) {
        questionText = textView.text;
        [textView resignFirstResponder];
        return NO;
    }
    
    return YES;
}

- (IBAction) switchAction:(id)sender
{
    //AudioServicesPlaySystemSound(0x450);
    
    anonymous = !anonymous;
    //NSLog (@"Anonymous voting: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:anonymous]]);
}

- (IBAction)startVoting:(id)sender
{
    if (questionText.length>0) {
        
        votingActive = YES;
        
        //Setup voting message
        NSMutableDictionary *newVotingObject = [[NSMutableDictionary alloc] init];
        [newVotingObject setObject:@"votingData" forKey:@"id"];
        [newVotingObject setObject:[NSNumber numberWithInt:votingID] forKey:@"votingID"];
        [newVotingObject setObject:[NSNumber numberWithBool:anonymous] forKey:@"anonymous"];
        [newVotingObject setObject:[NSNumber numberWithBool:answerType] forKey:@"answerType"];
        [newVotingObject setObject:questionText forKey:@"questionText"];
        
        // Send to clients
        [self.delegate sendVotingData:newVotingObject];
        
        
        [self.navigationController pushViewController:voteResultView_iPad animated:YES];
        [voteResultView_iPad.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
        
        // Setup voting result controller data
        voteResultView_iPad.broadcastTitleString = broadcastTitleString;
        voteResultView_iPad.numberOfListenersCount = numberOfListenersCount;
        
        if (!voteResultView_iPad.voteResultsArray) {
            
            voteResultView_iPad.voteResultsArray = [[NSMutableArray alloc] init];
        }
        
        [voteResultView_iPad createVote:votingID withQuestion:questionText withAnswerType:answerType withAnonymous:anonymous];
        
        
        // Post cleanup
        votingID = votingID + 1;
        questionText = @"";
        [voteTable reloadData];
        
        
    }
}



#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section < 3) {
        return 1;
    }
    return 2;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if (section == 1 || section == 3) {
        return 30;
    }
    return 10;
}


-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *headerString = nil;
    if (section == 1) {
        headerString = SMLocalizedString(@"Question",nil);
    }
    if (section == 3) {
        headerString = SMLocalizedString(@"Possible answers",nil);
    }
    
    
    return headerString;
    
    
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    CustomHeader *customHeader = [[CustomHeader alloc] init];
    customHeader.titleLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    return customHeader;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (indexPath.section == 1)
    {
        return 80;
    }
    return 44;
}


// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellVote *cell = (CellVote *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellVote" owner:self options:nil];
        cell = cellVote;
    }
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    cell.accessoryView = nil;
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    cell.backgroundColor = [UIColor whiteColor];
    /*
    CGRect frame = CGRectMake(0.0, 0.0, 30, 30);
    UIImageView* checkmarkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
    checkmarkView.frame = frame;
    */
    //[cell hideCounter:YES];
    
    if (indexPath.section == 3) {
        
        if (indexPath.row == answerType) {
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        }
    }
    
    if (indexPath.section == 0) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.selectionStyle = UITableViewCellSelectionStyleGray;
        [cell setTitle:[voteArray objectAtIndex:indexPath.row]];
        [cell hideTextView:YES];
        [cell hideTitle:NO];
        [cell hideSwitch:YES];
        /*
        if (votingActive) {
            [cell hideCounter:NO];
            NSString *counterString = [NSString stringWithFormat:@"%i/%i", [voteResultArray count], numberOfListenersCount];
            [cell setCounter:counterString];
        }
        */
    }
    
    if (indexPath.section == 1) {
        [cell setQuestion:questionText];
        [cell hideTextView:NO];
        [cell hideTitle:YES];
        [cell hideSwitch:YES];
    }
    
    if (indexPath.section == 2) {
        [cell setTitle:[voteArray objectAtIndex:(indexPath.row+2)]];
        [cell hideTextView:YES];
        [cell hideTitle:NO];
        [cell hideSwitch:NO];
        [cell setSwitchState:anonymous];
    }
    if (indexPath.section == 3) {
        [cell setTitle:[voteArray objectAtIndex:(indexPath.row+3)]];
        [cell hideTextView:YES];
        [cell hideTitle:NO];
        [cell hideSwitch:YES];
    }
    
    return cell;
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    //AudioServicesPlaySystemSound(0x450);
    [voteTable deselectRowAtIndexPath:[voteTable indexPathForSelectedRow] animated:YES];
    
    if (indexPath.section == 0) {
        voteResultView_iPad.broadcastTitleString = broadcastTitleString;
        [self.navigationController pushViewController:voteResultView_iPad animated:YES];
        [voteResultView_iPad.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    }
    
    if (indexPath.section == 3 ) {
        answerType = !answerType;
        [voteTable reloadData];
        [voteTable setNeedsDisplay];
        
       // //NSLog (@"Answer type: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:answerType]]);
    }
}



#pragma mark -
#pragma mark OTHER

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}


@end

