//
//  MessageView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 12.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellMessage.h"
#import "CustomHeaderMessages.h"
#import <AudioToolbox/AudioToolbox.h>
#import "SpeakermateAppDelegate_iPhone.h"
#import "LocalizationSystem.h"

@protocol MessageDelegate;
@interface MessageView_iPhone : UIViewController <UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, UITextFieldDelegate>
{
    IBOutlet UIView *animationView;
    IBOutlet UIView *idCardView;
    IBOutlet UIView *messageView;
    IBOutlet UITextField *nameField;
    IBOutlet UITextView *textView;
    IBOutlet UIButton *nameButton;
    IBOutlet UITableView *messagesTable;
    IBOutlet CellMessage *cellMessage;
    IBOutlet UIButton *sendButton;
    IBOutlet UIImageView *sendButtonBGView;
    IBOutlet FBLoginView *loginView;
    IBOutlet UILabel *loginLabel;
    
    NSMutableArray *messagesArray;
    NSMutableArray *filteredMessagesArray;
    BOOL transitioning;
    NSString *mode;
    id <MessageDelegate> __unsafe_unretained delegate;
    BOOL star;
    BOOL filterEnable;
}

- (void)updateMessagesList;
- (void)updateMessagesCounter;

- (IBAction) setName:(id)sender;


@property (nonatomic, strong) NSString *mode;
@property(nonatomic, unsafe_unretained) id <MessageDelegate> delegate;
@property(nonatomic,retain) NSMutableArray *messagesArray;

@property (weak, nonatomic) IBOutlet FBLoginView *loginView;

@end

@protocol MessageDelegate <NSObject>
@optional
- (void)sendMessage:(NSDictionary *) message;
- (void)updateMessagesCounter:(NSInteger) index;

@end