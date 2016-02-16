//
//  MessageView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 01.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "MessageView_iPad.h"
#import <QuartzCore/QuartzCore.h>

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)


@implementation MessageView_iPad
@synthesize mode, delegate, messagesArray, loginView = _loginView;
#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];

    
    self.navigationItem.title = SMLocalizedString(@"Messages", nil);
    
    [sendButton setBackgroundImage:[[UIImage imageNamed:@"messages_sendView_button.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    sendButton.titleLabel.textColor = [UIColor blueColor];
    sendButton.titleLabel.shadowOffset = CGSizeMake (0,1);
    sendButton.titleLabel.shadowColor = [UIColor whiteColor];
    [sendButton setTitle:SMLocalizedString(@"SEND", nil) forState:UIControlStateNormal];
    
    star = NO;
    filteredMessagesArray = [[NSMutableArray alloc] init];
    // Position views
    
    //sendButton.frame = CGRectMake(5, 150, 310, 50);
    //sendButtonBGView.frame = CGRectMake(0, 150, 320, 50);
    
    [self.view addSubview:animationView];
    [animationView addSubview:idCardView];
    [animationView addSubview:messageView];
    
    transitioning = NO;
    
    messagesTable.hidden = YES;
    
    loginLabel.text = SMLocalizedString(@"To send a message, please login to your Facebook account or enter your name", nil);
    nameField.placeholder = SMLocalizedString(@"YOUR NAME", nil);
    
    if ([mode isEqualToString:@"SPEAK"]) {
        animationView.hidden = YES;
        messagesTable.hidden = NO;
        
        messageView.frame = CGRectMake(0, 0, 320, 420);
        
        UIBarButtonItem *doneButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-star.png"] style:UIBarButtonItemStylePlain target:self action:@selector(starFilter)];
        self.navigationItem.rightBarButtonItem = doneButtonItem;
        filterEnable = NO;
    }
    /*
    else if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        
        nameField.placeholder = SMLocalizedString(@"YOUR NAME", nil);
        loginLabel.text = SMLocalizedString(@"To send a message, please login to your Facebook account or enter your name", nil);
        
        if ([[NSUserDefaults standardUserDefaults] boolForKey:@"facebookConnected"] == YES) {
            
            [textView becomeFirstResponder];
            [textView setDelegate:self];
            [textView setReturnKeyType:UIReturnKeyDefault];
            
            idCardView.hidden = YES;
            messageView.hidden = NO;
            
        }
        else {
            
            // Ask for the required permissions
            self.loginView.readPermissions = @[@"basic_info"];
            // Login to Facebook!
            idCardView.hidden = NO;
            messageView.hidden = YES;
            
        }
    }
     */
}

-(void) viewWillAppear:(BOOL)animated {
    NSInteger p;
    if ((p = [messagesTable numberOfSections]) > 0) {
        NSIndexPath* ip1 = [NSIndexPath indexPathForRow: 0 inSection:([messagesTable numberOfSections]-1)];
        [messagesTable scrollToRowAtIndexPath:ip1 atScrollPosition:UITableViewScrollPositionBottom animated:NO];
    }
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        if ([[NSUserDefaults standardUserDefaults] boolForKey:@"facebookConnected"] == YES) {
            
            [nameButton setTitle:[[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] forState:UIControlStateNormal];
            
            [textView becomeFirstResponder];
            [textView setDelegate:self];
            [textView setReturnKeyType:UIReturnKeyDefault];
            
            idCardView.hidden = YES;
            messageView.hidden = NO;
            
        }
        else {
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] != nil) {
                [nameButton setTitle:[[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] forState:UIControlStateNormal];
                [textView becomeFirstResponder];
                [textView setDelegate:self];
                [textView setReturnKeyType:UIReturnKeyDefault];
                
                idCardView.hidden = YES;
                messageView.hidden = NO;
            }
            else {
                
                //loginLabel.text = SMLocalizedString(@"To send a message, please login to your Facebook account or enter your name", nil);
                
                // Ask for the required permissions
                self.loginView.readPermissions = @[@"basic_info"];
                // Login to Facebook!
                idCardView.hidden = NO;
                messageView.hidden = YES;
            }
        }
    }

    
    
    
    
    
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    [self repositionView];

}


#pragma mark -
#pragma mark METHODS

- (BOOL)disablesAutomaticKeyboardDismissal {
    return NO;
}

- (BOOL)textViewShouldBeginEditing:(UITextView *)textView
{
    [self repositionView];
    return YES;
}

- (void)textViewDidBeginEditing:(UITextView *)textV
{
    
    [self repositionView];
     
    //if (textView.text.length >0) {
    //    sendButton.enabled = YES;
    //}
    //return YES;
    
}

- (BOOL)textViewShouldEndEditing:(UITextView *)textV
{
    [textView resignFirstResponder];
    return YES;
}


-(void) repositionView
{
    /*
    textView.frame = CGRectMake(0, 30, 320, self.view.frame.size.height-80);
    sendButtonBGView.frame = CGRectMake(0, self.view.frame.size.height-50, 320, 50);
    sendButton.frame = CGRectMake(5, self.view.frame.size.height-50, 310, 50);
    */
    //[sendButton setNeedsDisplay];
    //[textView resignFirstResponder];
}


-(void) starFilter
{
    filterEnable = !filterEnable;
    if (filterEnable == YES) {
        [self refreshFilteredArray];
        self.navigationItem.rightBarButtonItem.image = [UIImage imageNamed:@"bar-button-star-yellow.png"];
        if (IS_IOS7_AND_UP) {
            self.navigationItem.rightBarButtonItem.tintColor = [UIColor yellowColor];
        }
    }
    if (filterEnable == NO) {
        self.navigationItem.rightBarButtonItem.image = [UIImage imageNamed:@"bar-button-star.png"];
        if (IS_IOS7_AND_UP) {
            self.navigationItem.rightBarButtonItem.tintColor = [UIColor whiteColor];
        }
    }
    [messagesTable reloadData];
}

- (void)updateMessagesList {
    [messagesTable reloadData];
}


-(void)performTransition
{
	CATransition *transition = [CATransition animation];
	transition.duration = 0.4;
	transition.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    //transition.type = kCATransitionFade;
    
	transition.type = kCATransitionPush;
	transition.subtype = kCATransitionFromTop;
	
	transitioning = YES;
	transition.delegate = self;
	
	[animationView.layer addAnimation:transition forKey:nil];
}

-(void)animationDidStop:(CAAnimation *)theAnimation finished:(BOOL)flag
{
	transitioning = NO;
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    //[self textFieldFinished:textField];
}

- (BOOL)textFieldShouldReturn:(UITextField *)currentTextField {
    
    [self textFieldFinished:currentTextField];
    
    [nameField resignFirstResponder];
	return YES;
}

- (IBAction) textFieldFinished:(id)sender
{
   // //NSLog(@"BAMS");
    
    [sender resignFirstResponder];
    [[NSUserDefaults standardUserDefaults] setObject:nameField.text forKey:@"userName"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [nameButton setTitle:nameField.text forState:UIControlStateNormal];
    
    [self performTransition];
    
    idCardView.hidden = YES;
    messageView.hidden = NO;
    
    [textView becomeFirstResponder];
    textView.keyboardType =UIKeyboardTypeDefault;
    [textView setDelegate:self];
    [textView setReturnKeyType:UIReturnKeyDone];
    
}

- (IBAction) setName:(id)sender
{
    [nameField becomeFirstResponder];
    nameField.keyboardType =UIKeyboardTypeDefault;
    [nameField setDelegate:self];
    [nameField setReturnKeyType:UIReturnKeyDone];
    [nameField addTarget:self action:@selector(textFieldFinished:) forControlEvents:UIControlEventEditingDidEndOnExit];
    
    [self performTransition];
    
    idCardView.hidden = NO;
    messageView.hidden = YES;
    
}

- (IBAction) send:(id)sender
{
    //AudioServicesPlaySystemSound(0x450);
    if (textView.text.length >0) {
        [self sendMessage:nil];
    }
    //[textView resignFirstResponder];
}

- (IBAction) markStar:(id)sender
{
    UIButton *sButton = (UIButton *)sender;
    star = !star;
    
    NSMutableDictionary *messageItem;
    
    if (filterEnable) {
        messageItem = [filteredMessagesArray objectAtIndex:sButton.tag];
    }
    else{
        messageItem = [messagesArray objectAtIndex:sButton.tag];
    }
    
    if (star == YES) {
        [sButton setImage:[UIImage imageNamed:@"star_yellow.png"] forState:UIControlStateNormal];
        [sButton setImage:[UIImage imageNamed:@"star_yellow.png"] forState:UIControlStateHighlighted];
        NSNumber *starEnabled = [NSNumber numberWithBool:star];
        
        [messageItem setValue:starEnabled forKey:@"star"];
        //[filteredMessagesArray addObject:messageItem];
    }
    if (star == NO) {
        [sButton setImage:[UIImage imageNamed:@"star_gray.png"] forState:UIControlStateNormal];
        [sButton setImage:[UIImage imageNamed:@"star_gray.png"] forState:UIControlStateHighlighted];
        NSNumber *starEnabled = [NSNumber numberWithBool:star];
        [messageItem setValue:starEnabled forKey:@"star"];
        //[filteredMessagesArray removeObject:messageItem];
        if (filterEnable) {
            [messagesTable reloadData];
        }
    }
    //[self refreshFilteredArray];
}

- (void) sendMessage: (NSDictionary *) message
{
    NSMutableDictionary *newMessageObject = [[NSMutableDictionary alloc] init];
    [newMessageObject setObject:@"message" forKey:@"id"];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"facebookConnected"] == YES) {
        [newMessageObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] forKey:@"name"];
    }
    else {
        [newMessageObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] forKey:@"name"];
    }
    [newMessageObject setObject:textView.text forKey:@"message"];
    
    
    [self.delegate sendMessage:newMessageObject];
    [self performTransition];
    textView.text = nil;
}

- (void)updateMessagesCounter
{
    [self.delegate updateMessagesCounter:[messagesArray count]];
}

#pragma mark - LoginView Delegate Methods
/*
 * Handle the logged in scenario
 */
- (void)loginViewShowingLoggedInUser:(FBLoginView *)loginView {
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        // Fetch user data
        [FBRequestConnection
         startForMeWithCompletionHandler:^(FBRequestConnection *connection,
                                           id<FBGraphUser> user,
                                           NSError *error) {
             if (!error) {
                 NSString *facebookUserName = user.name;
                 [[NSUserDefaults standardUserDefaults] setObject:facebookUserName forKey:@"facebookUser"];
                 [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"facebookConnected"];
                 [[NSUserDefaults standardUserDefaults] setObject:nil forKey:@"userName"];
                 [[NSUserDefaults standardUserDefaults] synchronize];
             }
         }];
        
        [self performTransition];
        
        idCardView.hidden = YES;
        messageView.hidden = NO;
        
        [textView becomeFirstResponder];
        textView.keyboardType =UIKeyboardTypeDefault;
        [textView setDelegate:self];
        [textView setReturnKeyType:UIReturnKeyDone];
    }
}

#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (filterEnable) {
        return [filteredMessagesArray count];
    }
    return [messagesArray count];
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1 ;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight =0.0f;
    
    NSMutableDictionary *messageItem;
    if (filterEnable) {
        messageItem = [filteredMessagesArray objectAtIndex:indexPath.section];
    }
    else{
        messageItem = [messagesArray objectAtIndex:indexPath.section];
    }
    NSString *temp =[messageItem objectForKey:@"message"];
    CGSize size = [temp   sizeWithFont:[UIFont boldSystemFontOfSize:18.0f] constrainedToSize:CGSizeMake(270, 5000) lineBreakMode:0];
    rowHeight = size.height+20;
    return rowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 24;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    CustomHeaderMessages *customHeader = [[CustomHeaderMessages alloc] init];
    customHeader.titleLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    return customHeader;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}

-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *headerString;
    NSDictionary *messageItem;
    
    if (filterEnable) {
        messageItem = [filteredMessagesArray objectAtIndex:section];
    }
    else{
        messageItem = [messagesArray objectAtIndex:section];
    }
    
    headerString = [messageItem objectForKey:@"name"];
    return headerString;
}

// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
    static NSString *MyIdentifier = @"MyIdentifier";
    CellMessage *cell = (CellMessage *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellMessage" owner:self options:nil];
        cell = cellMessage;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    
    //NSDictionary *messageItem = [messagesArray objectAtIndex:indexPath.section];
    
    NSDictionary *messageItem;
    
    if (filterEnable) {
        messageItem = [filteredMessagesArray objectAtIndex:indexPath.section];
    }
    else{
        messageItem = [messagesArray objectAtIndex:indexPath.section];
    }
    
    
    [cell setMessage:[messageItem objectForKey:@"message"]];
    [cell setTag:indexPath.section];
    [cell setStarButtonImage:[[messageItem valueForKey:@"star"] boolValue]];
    
	return cell;
    
    
}


#pragma mark Table view delegate

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    if (filterEnable) {
        return NO;
    }
    return YES;
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)aTableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete;
}


- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
	
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        
        [messagesArray removeObjectAtIndex:indexPath.section ];
        [tableView deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationFade];
        //[self refreshFilteredArray];
        [messagesTable reloadData];
        [self updateMessagesCounter];
    }
}


-(void) refreshFilteredArray {
    [filteredMessagesArray removeAllObjects];
    for (int i = 0; i<[messagesArray count]; i++) {
        NSDictionary *messageItem;
        messageItem = [messagesArray objectAtIndex:i];
        if ([[messageItem valueForKey:@"star"] boolValue]) {
            [filteredMessagesArray addObject:messageItem];
        }
    }
}




#pragma mark -
#pragma mark OTHER

- (void) viewWillDisappear:(BOOL)animated
{
    [textView resignFirstResponder];
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    
    [[NSNotificationCenter defaultCenter] removeObserver: self];
    
}


@end
