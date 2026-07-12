import { ReactElement } from "react";
import AppStore from "./apps/AppStore";
import Calculator from "./apps/Calculator";
import Camera from "./apps/Camera";
import Contacts from "./apps/Contacts";
import Gallery from "./apps/Gallery";
import GuessIt from "./apps/GuessIt";
import Instagram from "./apps/Instagram";
import Lovely from "./apps/Lovely";
import Mail from "./apps/Mail";
import Messages from "./apps/Messages";
import NeedIt from "./apps/NeedIt";
import Notes from "./apps/Notes";
import Phone from "./apps/Phone";
import Settings from "./apps/Settings";
import Sneaky from "./apps/Sneaky";
import Stack from "./apps/Stack";
import Threadly from "./apps/Threadly";
import Twitter from "./apps/Twitter";
import Voicemail from "./apps/Voicemail";

export const elements: { [key: string]: ReactElement } = {
  ["phone"]: <Phone />,
  ["messages"]: <Messages />,
  ["contacts"]: <Contacts />,
  ["mail"]: <Mail />,
  ["camera"]: <Camera />,
  ["gallery"]: <Gallery />,
  ["twitter"]: <Twitter />,
  ["instagram"]: <Instagram />,
  ["threadly"]: <Threadly />,
  ["lovely"]: <Lovely />,
  ["notes"]: <Notes />,
  ["calculator"]: <Calculator />,
  ["appstore"]: <AppStore />,
  ["stack"]: <Stack />,
  ["sneaky"]: <Sneaky />,
  ["guessit"]: <GuessIt />,
  ["needit"]: <NeedIt />,
  ["settings"]: <Settings />,
  ["voicemail"]: <Voicemail setPage={() => {}} args={{}} />,
};
