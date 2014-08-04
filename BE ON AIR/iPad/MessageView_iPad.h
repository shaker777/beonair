//
//  MessageView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 01.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellMessage.h"
#import "CustomHeaderMessages.h"
#import <AudioToolbox/AudioToolbox.h>
#import "NSObject+UINavigationController_KeyboardDismiss.h"
#import "SpeakermateAppDelegate_iPad.h"
#import "LocalizationSystem.h"

@protocol MessageDelegate;
@interface MessageView_iPad : UIViewController<UINavigationControllerDelegate,UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UITextViewDelegate>
{
    IBOutlet UIView *animationView;
    IBOutlet UIView *idCardView;
    IBOutlet UIView *messageView;
    IBOutlet UITextView *textView;
    IBOutlet UITableView *messagesTable;
    IBOutlet CellMessage *cellMessage;
    IBOutlet UIButton *sendButton;
    IBOutlet UIImageView *sendButtonBGView;
    IBOutlet FBLoginView *loginView;
    IBOutlet UILabel *loginLabel;
    
    IBOutlet UITextField *nameField;
    IBOutlet UIButton *nameButton;
    
    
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
- (void) repositionView;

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
- (void)messagesDismissPopover;
@end